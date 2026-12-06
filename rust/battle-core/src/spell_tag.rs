//! Knockout counter allocation happens before the holder leaves play or prizes are taken.

use super::*;

#[derive(Clone, Debug, Serialize)]
pub(super) struct Pending {
    pub(super) owner: usize,
    source: Slot,
    remaining: u8,
}

impl Battle {
    pub(super) fn start_spell_tag(&mut self, owner: usize, source: Slot) -> bool {
        let holder = self.players[owner]
            .slot(source)
            .expect("knockout source exists");
        if owner == self.acting
            || !holder.knocked_out_by_damage
            || self.rules.element(holder) != Element::P
            || !self.rules.active_tools(holder).any(|tool| matches!(tool, equipment::Tool::SpellTag))
            || self.side_field(1 - owner).next().is_none()
        {
            return false;
        }
        self.pending_spell = Some(Pending {
            owner,
            source,
            remaining: 4,
        });
        self.phase = Phase::SpellCounters;
        true
    }

    pub(super) fn spell_counter_actions(&self, actions: &mut Vec<Action>) {
        if let Some(pending) = &self.pending_spell {
            actions.extend(
                lifecycle::player_slots(&self.players[1 - pending.owner])
                    .filter(|&target| self.players[1 - pending.owner].slot(target).is_some())
                    .map(|target| Action::PlaceSpellCounter { target }),
            );
        }
    }

    pub(super) fn place_spell_counter(
        &mut self,
        target: Slot,
        events: &mut Vec<Event>,
    ) -> Result<(), String> {
        let pending = self
            .pending_spell
            .as_ref()
            .ok_or("no Spell Tag allocation")?;
        let owner = pending.owner;
        if self.players[1 - owner].slot(target).is_none() { return Err("Spell Tag target is empty".into()); }
        let blocked = self.opposing_counters_blocked(1 - owner, target);
        if !blocked {
            let pokemon = self.players[1 - owner].slot_mut(target)?;
            pokemon.damage = pokemon.damage.saturating_add(10);
        }
        let pending = self.pending_spell.as_mut().expect("allocation exists");
        pending.remaining -= 1;
        if pending.remaining == 0 {
            let pending = self.pending_spell.take().expect("allocation complete");
            self.finalize_knockout(owner, pending.source, events);
        }
        Ok(())
    }
}
