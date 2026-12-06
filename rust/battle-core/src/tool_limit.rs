//! Let the owner choose which Tool remains when an Ability's limit disappears.
use super::*;

#[derive(Clone, Copy)]
pub(super) enum Resume { Phase(Phase), Turn, Knockouts }

#[derive(Clone)]
pub(super) struct Pending {
    pub(super) owner: usize,
    target: Slot,
    resume: Resume,
}

#[derive(Debug, Serialize)]
pub(super) struct View {
    owner: usize,
    target: Slot,
    tools: Vec<String>,
}

impl Battle {
    fn excess_tools(&self) -> Option<(usize, Slot)> {
        for owner in [self.acting, 1 - self.acting] {
            for target in lifecycle::player_slots(&self.players[owner]) {
                let Some(pokemon) = self.players[owner].slot(target) else { continue; };
                if pokemon.tool_ids().count() > self.tool_limit(pokemon) { return Some((owner, target)); }
            }
        }
        None
    }

    pub(super) fn start_tool_limit_cleanup(&mut self, resume: Resume) -> bool {
        if self.pending_tool_limit.is_some() { return true; }
        let Some((owner, target)) = self.excess_tools() else { return false; };
        self.pending_tool_limit = Some(Pending { owner, target, resume });
        self.phase = Phase::ToolLimitCleanup;
        true
    }

    pub(super) fn tool_limit_view(&self) -> Option<View> {
        let pending = self.pending_tool_limit.as_ref()?;
        let pokemon = self.players[pending.owner].slot(pending.target)?;
        Some(View { owner: pending.owner, target: pending.target, tools: pokemon.tool_ids().cloned().collect() })
    }

    pub(super) fn tool_limit_actions(&self, actions: &mut Vec<Action>) {
        if let Some(view) = self.tool_limit_view() {
            actions.extend((0..view.tools.len()).map(|index| Action::KeepTool { index }));
        }
    }

    pub(super) fn advance_tool_limit(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let Action::KeepTool { index } = action else { return Err("tool limit requires one retained Tool".into()); };
        if self.tool_limit_view().is_none_or(|view| index >= view.tools.len()) { return Err("invalid retained Tool".into()); }
        let pending = self.pending_tool_limit.take().ok_or("tool limit choice is absent")?;
        let pokemon = self.players[pending.owner].slot_mut(pending.target)?;
        let mut cards = pokemon.take_tools();
        let kept = cards.remove(index);
        pokemon.add_tool(kept);
        self.players[pending.owner].discard_cards(cards);
        if self.start_tool_limit_cleanup(pending.resume) { return Ok(()); }
        match pending.resume {
            Resume::Phase(phase) => {
                self.phase = phase;
                if phase == Phase::Main && self.players.iter().any(|player| player.active.iter().chain(&player.bench).any(|pokemon| self.is_knocked_out(pokemon))) {
                    self.return_to_main = true;
                    self.check_knockouts(events);
                }
            }
            Resume::Turn => self.complete_turn(events),
            Resume::Knockouts => self.check_knockouts(events),
        }
        Ok(())
    }
}
