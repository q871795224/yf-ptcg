//! Effects lasting until a specified turn, attached either to a Pokémon or a player.
use super::*;

#[derive(Clone, Copy, Debug, Deserialize, PartialEq, Eq)]
#[serde(rename_all = "snake_case")]
pub(super) enum Rule {
    DoomDream,
    NoPrizes,
    ExtraPrizes,
    DelayedExtraPrizes,
    UnlimitedAttach,
    Smokescreen,
    SmokePassed,
    Shell,
    AttackLock,
    ChosenAttackLock,
    Endure,
    Boost,
    OutgoingReduction,
    HealLock,
    ItemLock,
    SpecialEnergyLock,
    TrainerLock,
}

#[derive(Clone, Copy, Debug, Deserialize)]
pub(super) struct Marker {
    pub(super) rule: Rule,
    pub(super) amount: u16,
    pub(super) turn: u64,
    pub(super) attack: usize,
}

impl Pokemon {
    pub(super) fn attack_committed(&self, attack: usize, turn: u64) -> bool {
        self.confusion_ready == Some((attack, turn)) || self.turn_markers.iter().any(|marker| marker.rule == Rule::SmokePassed && marker.turn == turn && marker.attack == attack)
    }

    pub(super) fn can_heal(&self, turn: u64) -> bool {
        !self
            .turn_markers
            .iter()
            .any(|marker| marker.rule == Rule::HealLock && marker.turn == turn)
    }
    pub(super) fn heal(&mut self, amount: u16, turn: u64) -> u16 {
        let actual = if self.can_heal(turn) {
            amount.min(self.damage)
        } else {
            0
        };
        self.damage -= actual;
        actual
    }
    pub(super) fn attack_boost(&self, turn: u64, attack: usize) -> u16 {
        self.turn_markers
            .iter()
            .filter(|marker| {
                marker.rule == Rule::Boost && marker.turn == turn && marker.attack == attack
            })
            .fold(0u16, |total, marker| total.saturating_add(marker.amount))
    }
    pub(super) fn outgoing_reduction(&self, turn: u64) -> u16 {
        self.turn_markers
            .iter()
            .filter(|marker| marker.rule == Rule::OutgoingReduction && marker.turn == turn)
            .fold(0u16, |total, marker| total.saturating_add(marker.amount))
    }
}

impl Action {
    pub(super) fn hand_card(&self) -> Option<&str> {
        match self {
            Self::Attach { uid, .. }
            | Self::AttachTool { uid, .. }
            | Self::PlayStadium { uid }
            | Self::DrawSupporter { uid }
            | Self::PlayTrainer { uid, .. } => Some(uid),
            Self::MoveEnergy { item, .. }
            | Self::Switch { item, .. }
            | Self::RareCandy { item, .. } => Some(item),
            _ => None,
        }
    }
}

impl Battle {
    pub(super) fn action_blocked_by_turn_rule(&self, action: &Action) -> bool {
        if self.phase != Phase::Main {
            return false;
        }
        let Some(uid) = action.hand_card() else {
            return false;
        };
        let kind = self.rules.card_kinds.get(uid);
        let locks = self.card_locks[self.acting];
        locks[0] == Some(self.turn) && kind == Some(&zone::CardKind::Item)
            || locks[1] == Some(self.turn) && kind == Some(&zone::CardKind::SpecialEnergy)
            || locks[2] == Some(self.turn)
                && matches!(
                    kind,
                    Some(
                        zone::CardKind::Item
                            | zone::CardKind::Tool
                            | zone::CardKind::Supporter
                            | zone::CardKind::Stadium
                    )
                )
    }
}
