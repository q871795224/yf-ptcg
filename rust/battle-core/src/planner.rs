//! V2.1 search policy, shared by hosts that supply legal rule-engine transitions.

const MAX_NODES_PER_ACTION: usize = 8;
const MAX_PLIES: usize = 4;
const WIDTH: usize = 4;

pub enum Turn {
    Finished,
    Blocked,
    Play,
}

pub trait Rules {
    type Position;
    type Action;

    fn turn(&mut self, position: &Self::Position) -> Turn;
    fn maximizing(&mut self, position: &Self::Position) -> bool;
    fn actions(&mut self, position: &Self::Position) -> Vec<Self::Action>;
    fn successor(
        &mut self,
        position: &Self::Position,
        action: &Self::Action,
    ) -> Option<Self::Position>;
    fn evaluate(&mut self, position: &Self::Position) -> f64;
    fn dispose(&mut self, position: Self::Position);
}

pub fn choose<R: Rules>(rules: &mut R, root: &R::Position, actions: &[R::Action]) -> Option<usize> {
    let mut best = None;
    let mut best_value = f64::NEG_INFINITY;
    for (index, action) in actions.iter().enumerate() {
        let mut nodes = 1;
        let Some(child) = rules.successor(root, action) else {
            continue;
        };
        let value = search(
            rules,
            &child,
            MAX_PLIES - 1,
            &mut nodes,
            best_value,
            f64::INFINITY,
        );
        rules.dispose(child);
        if value > best_value {
            best_value = value;
            best = Some(index);
        }
    }
    best
}

fn search<R: Rules>(
    rules: &mut R,
    position: &R::Position,
    depth: usize,
    nodes: &mut usize,
    mut alpha: f64,
    mut beta: f64,
) -> f64 {
    match rules.turn(position) {
        Turn::Finished => return rules.evaluate(position) * (1.0 + 0.001 * depth as f64),
        Turn::Blocked => return rules.evaluate(position),
        Turn::Play => {}
    }
    if depth == 0 || *nodes >= MAX_NODES_PER_ACTION {
        return rules.evaluate(position);
    }
    let maximizing = rules.maximizing(position);
    let mut best = if maximizing {
        f64::NEG_INFINITY
    } else {
        f64::INFINITY
    };
    for action in rules.actions(position).into_iter().take(WIDTH) {
        if *nodes >= MAX_NODES_PER_ACTION {
            break;
        }
        *nodes += 1;
        let Some(child) = rules.successor(position, &action) else {
            continue;
        };
        let value = search(rules, &child, depth - 1, nodes, alpha, beta);
        rules.dispose(child);
        if maximizing {
            best = best.max(value);
            alpha = alpha.max(best);
        } else {
            best = best.min(value);
            beta = beta.min(best);
        }
        if alpha >= beta {
            break;
        }
    }
    if best.is_infinite() {
        rules.evaluate(position)
    } else {
        best
    }
}
