//! Roadblock limits the opponent's Bench and lets its owner choose excess Pokémon.
use super::*;

#[derive(Clone)]
pub(super) struct Pending {
    pub(super) owner: usize,
    resume: Phase,
    end_turn: bool,
}

impl Battle {
    pub(super) fn bench_limit(&self, side: usize) -> usize {
        if self.side_field(1 - side).any(|pokemon| matches!(self.rules.passive(pokemon), Some(passive::Passive::Roadblock))) {
            4
        } else {
            lifecycle::BENCH_LIMIT
        }
    }

    fn excess_bench_owner(&self) -> Option<usize> {
        [self.acting, 1 - self.acting].into_iter()
            .find(|&side| self.players[side].bench.len() > self.bench_limit(side))
    }

    pub(super) fn start_bench_limit_cleanup(&mut self, end_turn: bool) -> bool {
        if self.pending_bench_limit.is_some() { return true; }
        let Some(owner) = self.excess_bench_owner() else { return false; };
        self.pending_bench_limit = Some(Pending { owner, resume: self.phase, end_turn });
        self.phase = Phase::BenchLimitCleanup;
        true
    }

    pub(super) fn bench_limit_actions(&self, actions: &mut Vec<Action>) {
        if let Some(pending) = &self.pending_bench_limit {
            actions.extend((0..self.players[pending.owner].bench.len()).map(|bench| Action::DiscardBenchForLimit { bench }));
        }
    }

    pub(super) fn advance_bench_limit(&mut self, action: Action, events: &mut Vec<Event>) -> Result<(), String> {
        let Action::DiscardBenchForLimit { bench } = action else { return Err("bench limit requires a discard choice".into()); };
        let pending = self.pending_bench_limit.as_ref().ok_or("bench limit cleanup is absent")?;
        if bench >= self.players[pending.owner].bench.len() { return Err("invalid bench limit choice".into()); }
        let player = &mut self.players[pending.owner];
        let removed = player.bench.remove(bench);
        player.discard_cards(removed.underneath);
        player.discard_card(removed.uid);
        player.discard_cards(removed.energy);
        player.discard_cards(removed.tool.into_iter().chain(removed.extra_tools));
        self.refresh_ability_suppression();
        if let Some(owner) = self.excess_bench_owner() {
            self.pending_bench_limit.as_mut().expect("cleanup exists").owner = owner;
        } else {
            let pending = self.pending_bench_limit.take().expect("cleanup exists");
            self.phase = pending.resume;
            if pending.end_turn { self.complete_turn(events); }
        }
        Ok(())
    }
}
