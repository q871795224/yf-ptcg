//! Attack cost payment for fixed, wildcard and flexible energy supplies.

pub struct EnergyPool<T> {
    pub types: Vec<T>,
    pub amount: i64,
}

/// Pays typed costs in their first appearance order to match the existing rule engine.
pub fn can_pay<T: Eq>(cost: &[T], pools: &mut [EnergyPool<T>], colorless: &T, any: &T) -> bool {
    let mut required: Vec<(&T, i64)> = Vec::new();
    let mut colorless_due = 0;
    for element in cost {
        if element == colorless {
            colorless_due += 1;
        } else if let Some((_, count)) = required.iter_mut().find(|(kind, _)| *kind == element) {
            *count += 1;
        } else {
            required.push((element, 1));
        }
    }

    let mut wildcard = 0;
    for pool in pools.iter_mut() {
        if pool.types.len() == 1 && &pool.types[0] == any {
            wildcard += pool.amount;
            pool.amount = 0;
        }
    }

    for (element, count) in required {
        let mut missing = count;
        for pool in pools.iter_mut() {
            if pool.types.len() == 1 && &pool.types[0] == element {
                missing -= pool.amount;
                pool.amount = 0;
            }
        }
        if missing < 0 {
            // The leftover fixed supply may still pay a colorless cost.
            colorless_due += missing;
            continue;
        }
        for pool in pools.iter_mut() {
            if missing == 0 {
                break;
            }
            if pool.types.len() > 1 && pool.amount > 0 && pool.types.contains(element) {
                let used = pool.amount.min(missing);
                pool.amount -= used;
                missing -= used;
            }
        }
        if wildcard < missing {
            return false;
        }
        wildcard -= missing;
    }
    pools.iter().map(|pool| pool.amount).sum::<i64>() + wildcard >= colorless_due
}

#[cfg(test)]
mod tests {
    use super::*;

    fn pool(types: &[char], amount: i64) -> EnergyPool<char> {
        EnergyPool {
            types: types.to_vec(),
            amount,
        }
    }

    #[test]
    fn fixed_and_wildcard_supply_pay_mixed_costs() {
        let mut supplies = [pool(&['W'], 2), pool(&['C'], 2), pool(&['*'], 1)];
        assert!(can_pay(
            &['W', 'G', 'C', 'C', 'C'],
            &mut supplies,
            &'C',
            &'*'
        ));

        let mut supplies = [pool(&['W'], 2), pool(&['C'], 2)];
        assert!(!can_pay(&['W', 'G', 'C'], &mut supplies, &'C', &'*'));
    }

    #[test]
    fn flexible_supply_is_consumed_only_once() {
        let mut supplies = [pool(&['W', 'G'], 1)];
        assert!(!can_pay(&['W', 'G'], &mut supplies, &'C', &'*'));

        let mut supplies = [pool(&['W', 'G'], 2)];
        assert!(can_pay(&['G', 'C'], &mut supplies, &'C', &'*'));
    }
}
