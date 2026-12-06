//! Seeded PCG32 stream compatible with Godot 4.6 for replaying existing matches.
//! PCG algorithm by M. E. O'Neill (Apache-2.0), https://www.pcg-random.org/.
use std::collections::VecDeque;

const MULTIPLIER: u64 = 6_364_136_223_846_793_005;
const INCREMENT: u64 = (1_442_695_040_888_963_407 << 1) | 1;

#[derive(Clone)]
pub(super) struct Random {
    state: u64,
    pub(super) events: usize,
    planned: VecDeque<bool>,
}

impl Random {
    pub(super) fn new(seed: i64) -> Self {
        let mut stream = Self {
            state: INCREMENT.wrapping_add(seed as u64),
            events: 0,
            planned: VecDeque::new(),
        };
        stream.word();
        stream
    }

    fn word(&mut self) -> u32 {
        let previous = self.state;
        self.state = previous.wrapping_mul(MULTIPLIER).wrapping_add(INCREMENT);
        let bits = ((previous ^ (previous >> 18)) >> 27) as u32;
        bits.rotate_right((previous >> 59) as u32)
    }

    fn uniform_below(&mut self, size: u32) -> u32 {
        let discard_below = size.wrapping_neg() % size;
        loop {
            let draw = self.word();
            if draw >= discard_below {
                return draw % size;
            }
        }
    }

    pub(super) fn coin(&mut self) -> bool {
        self.draw_coin().0
    }

    pub(super) fn draw_coin(&mut self) -> (bool, bool) {
        if let Some(result) = self.planned.pop_front() { return (result, false); }
        self.events += 1;
        (self.uniform_below(2) == 1, true)
    }

    pub(super) fn install_coins(&mut self, results: Vec<bool>) { self.planned = results.into(); }

    pub(super) fn clear_planned(&mut self) { self.planned.clear(); }

    pub(super) fn shuffle<T>(&mut self, cards: &mut VecDeque<T>) {
        if cards.len() < 2 {
            return;
        }
        self.events += 1;
        for index in (1..cards.len()).rev() {
            cards.swap(index, self.uniform_below((index + 1) as u32) as usize);
        }
    }
}
