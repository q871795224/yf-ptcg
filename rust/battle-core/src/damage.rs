//! Numeric damage modifiers after the host resolves the applicable effects.

fn first_number(text: &str) -> i64 {
    let digits = text.trim_start_matches(|c: char| !c.is_ascii_digit());
    let len = digits.bytes().take_while(u8::is_ascii_digit).count();
    digits[..len].parse().unwrap_or(0)
}

pub fn weaken(damage: i64, amount: i64, additive: bool) -> i64 {
    if amount <= 0 {
        damage
    } else if additive {
        damage + amount
    } else {
        damage * amount
    }
}

pub fn calculate(
    printed: &str,
    attack_modifier: i64,
    attacker_modifier: i64,
    defender_modifier: i64,
    weakness: &str,
    resistance: &str,
) -> i64 {
    let base = first_number(printed);
    if base == 0 && printed != "0" && attack_modifier == 0 && attacker_modifier == 0 {
        return 0;
    }
    let boosted = base + attack_modifier + attacker_modifier;
    let weakened = weaken(boosted, first_number(weakness), weakness.contains('+'));
    (weakened - first_number(resistance) + defender_modifier).max(0)
}

#[cfg(test)]
mod tests {
    use super::calculate;

    #[test]
    fn damage_applies_affinity_between_attacker_and_defender_modifiers() {
        assert_eq!(calculate("30+", 5, 10, -5, "×2", "-20"), 65);
        assert_eq!(calculate("30", -5, 0, 0, "+20", ""), 45);
        assert_eq!(calculate("10", 0, 0, 0, "", "-20"), 0);
    }

    #[test]
    fn blank_damage_and_printed_zero_have_different_modifier_rules() {
        assert_eq!(calculate("", 0, 0, 10, "+20", ""), 0);
        assert_eq!(calculate("0", 0, 0, 10, "+20", ""), 30);
        assert_eq!(calculate("", 5, 0, 0, "×2", ""), 10);
    }
}
