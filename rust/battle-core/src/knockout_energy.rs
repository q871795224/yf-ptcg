//! Optional Energy transfers resolve before the knocked-out active leaves play.
use super::*;

#[derive(Clone, Debug)]
pub(super) struct Pending {
    pub(super) owner: usize,
    source: Slot,
    baton: bool,
    shares: VecDeque<usize>,
    selected: Vec<usize>,
}

#[derive(Serialize, Debug)]
pub(super) struct View {
    owner: usize,
    energy: Vec<(usize, String)>,
    targets: Vec<usize>,
    selected: Vec<usize>,
    limit: usize,
}

impl Battle {
    pub(super) fn start_knockout_energy(&mut self, owner: usize, source: Slot) -> bool {
        let pokemon = self.players[owner].slot(source).expect("knockout source exists");
        if source != Slot::Active || !pokemon.knocked_out_by_damage || owner == self.acting { return false; }
        let targets: Vec<_> = self.players[owner].bench.iter().enumerate().filter(|(_, pokemon)| !self.is_knocked_out(pokemon)).map(|(index, _)| index).collect();
        let shares = targets.iter().copied().flat_map(|index| {
            let count = self.rules.active_tools(&self.players[owner].bench[index]).filter(|tool| matches!(tool, equipment::Tool::ExpShare)).count();
            std::iter::repeat_n(index, count)
        }).collect();
        let baton = self.rules.active_tools(pokemon).any(|tool| matches!(tool, equipment::Tool::WishfulBaton)) && !targets.is_empty();
        self.pending_knockout_energy = Some(Pending { owner, source, baton, shares, selected: Vec::new() });
        if self.knockout_energy_view().is_none_or(|view| view.energy.is_empty()) {
            self.pending_knockout_energy = None; return false;
        }
        let pending = self.pending_knockout_energy.as_ref().expect("pending transfer exists");
        if !pending.baton && pending.shares.is_empty() { self.pending_knockout_energy = None; return false; }
        self.phase = Phase::KnockoutEnergy;
        true
    }

    pub(super) fn knockout_energy_view(&self) -> Option<View> {
        let pending = self.pending_knockout_energy.as_ref()?;
        let pokemon = self.players[pending.owner].slot(pending.source)?;
        Some(View { owner: pending.owner,
            energy: pokemon.energy.iter().enumerate().filter(|(_, uid)| self.rules.basic_energy.contains_key(*uid)).map(|(index, uid)| (index, uid.clone())).collect(),
            targets: if pending.baton { self.players[pending.owner].bench.iter().enumerate().filter(|(_, pokemon)| !self.is_knocked_out(pokemon)).map(|(index, _)| index).collect() }
                else { pending.shares.front().copied().into_iter().collect() },
            selected: pending.selected.clone(), limit: if pending.baton { 3 } else { 1 },
        })
    }

    pub(super) fn knockout_energy_actions(&self, actions: &mut Vec<Action>) {
        let Some(view) = self.knockout_energy_view() else { return; };
        let pending = self.pending_knockout_energy.as_ref().expect("pending transfer exists");
        if self.phase == Phase::KnockoutEnergyTarget {
            actions.extend(view.targets.into_iter().map(|bench| Action::ChooseKnockoutEnergyTarget { bench }));
        } else if pending.baton {
            if view.selected.len() < view.limit {
                actions.extend(view.energy.into_iter().filter(|(index, _)| !view.selected.contains(index)).map(|(index, _)| Action::SelectKnockoutEnergy { index }));
            }
            actions.extend(view.selected.into_iter().map(|index| Action::UnselectKnockoutEnergy { index }));
            actions.push(Action::ConfirmKnockoutEnergy);
        } else {
            actions.push(Action::ChooseKnockoutEnergy { index: None });
            actions.extend(view.energy.into_iter().map(|(index, _)| Action::ChooseKnockoutEnergy { index: Some(index) }));
        }
    }

    fn move_knockout_energy(&mut self, bench: usize, indices: &[usize]) -> Result<(), String> {
        let pending = self.pending_knockout_energy.as_ref().ok_or("knockout transfer is absent")?;
        let player = &mut self.players[pending.owner];
        let source = player.slot_mut(pending.source)?;
        let cards: Vec<_> = indices.iter().map(|&index| source.energy[index].clone()).collect();
        let mut indices = indices.to_vec(); indices.sort_unstable();
        for index in indices.into_iter().rev() { source.energy.remove(index); }
        player.bench[bench].energy.extend(cards);
        Ok(())
    }

    fn next_knockout_transfer(&mut self, events: &mut Vec<Event>) {
        let pending = self.pending_knockout_energy.as_mut().expect("pending transfer exists");
        pending.baton = false; pending.selected.clear();
        if !pending.shares.is_empty() && self.knockout_energy_view().is_some_and(|view| !view.energy.is_empty()) {
            self.phase = Phase::KnockoutEnergy;
        } else {
            let pending = self.pending_knockout_energy.take().expect("pending transfer exists");
            self.remove_knockout(pending.owner, pending.source, events);
        }
    }

    pub(super) fn advance_knockout_energy(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let mut legal = Vec::new(); self.knockout_energy_actions(&mut legal);
        if !legal.contains(&action) { return Err("invalid knockout Energy transfer".into()); }
        match action {
            Action::SelectKnockoutEnergy { index } => self.pending_knockout_energy.as_mut().expect("pending transfer exists").selected.push(index),
            Action::UnselectKnockoutEnergy { index } => self.pending_knockout_energy.as_mut().expect("pending transfer exists").selected.retain(|&selected| selected != index),
            Action::ConfirmKnockoutEnergy => {
                if self.pending_knockout_energy.as_ref().expect("pending transfer exists").selected.is_empty() { self.next_knockout_transfer(events); }
                else { self.phase = Phase::KnockoutEnergyTarget; }
            }
            Action::ChooseKnockoutEnergyTarget { bench } => {
                let indices = self.pending_knockout_energy.as_ref().expect("pending transfer exists").selected.clone();
                self.move_knockout_energy(bench, &indices)?;
                self.next_knockout_transfer(events);
            }
            Action::ChooseKnockoutEnergy { index } => {
                let bench = self.pending_knockout_energy.as_mut().expect("pending transfer exists").shares.pop_front().expect("Exp Share recipient exists");
                if let Some(index) = index { self.move_knockout_energy(bench, &[index])?; }
                self.next_knockout_transfer(events);
            }
            _ => unreachable!("only knockout transfer actions are enumerated"),
        }
        Ok(())
    }

    pub(super) fn legacy_knockout_energy(&mut self, side: usize, choices: &[usize]) -> Result<(), String> {
        let view = self.knockout_energy_view().ok_or("knockout transfer is absent")?;
        if self.phase == Phase::KnockoutEnergyTarget {
            let [choice] = choices else { return Err("Baton needs one recipient".into()); };
            let bench = *view.targets.get(*choice).ok_or("invalid Baton recipient")?;
            self.advance(side, Action::ChooseKnockoutEnergyTarget { bench })?;
        } else if self.pending_knockout_energy.as_ref().expect("pending transfer exists").baton {
            for &choice in choices {
                let index = view.energy.get(choice).ok_or("invalid Baton Energy")?.0;
                self.advance(side, Action::SelectKnockoutEnergy { index })?;
            }
            self.advance(side, Action::ConfirmKnockoutEnergy)?;
        } else {
            if choices.len() > 1 { return Err("Exp Share moves at most one Energy".into()); }
            let index = choices.first().map(|&choice| view.energy.get(choice).map(|entry| entry.0).ok_or("invalid Exp Share Energy")).transpose()?;
            self.advance(side, Action::ChooseKnockoutEnergy { index })?;
        }
        Ok(())
    }
}
