// Hundred Pushups + Fifty Pullups programs
// Flat list of sessions, each a set array. Last number in every session
// is the "max-out" set. The user can long-press any set to log a higher number.

window.PROGRAMS = {
  pushups: {
    name: 'Pushups',
    rest: 60,
    symbol: 'P',
    // Week, Day, sets
    sessions: [
      { week: 1, day: 1, sets: [2, 3, 2, 2, 3] },
      { week: 1, day: 2, sets: [3, 4, 2, 3, 4] },
      { week: 1, day: 3, sets: [4, 5, 4, 4, 5] },
      { week: 2, day: 1, sets: [4, 6, 4, 4, 6] },
      { week: 2, day: 2, sets: [5, 6, 4, 4, 7] },
      { week: 2, day: 3, sets: [5, 7, 5, 5, 8] },
      { week: 3, day: 1, sets: [10, 12, 7, 7, 9] },
      { week: 3, day: 2, sets: [10, 12, 8, 8, 12] },
      { week: 3, day: 3, sets: [11, 15, 9, 9, 13] },
    ],
    current: 6, // index of next unfinished session
  },
  pullups: {
    name: 'Pullups',
    rest: 90,
    symbol: 'U',
    sessions: [
      { week: 1, day: 1, sets: [1, 1, 1, 1, 2] },
      { week: 1, day: 2, sets: [1, 2, 1, 1, 2] },
      { week: 1, day: 3, sets: [2, 3, 2, 2, 3] },
      { week: 2, day: 1, sets: [2, 3, 2, 2, 4] },
      { week: 2, day: 2, sets: [3, 4, 2, 2, 5] },
      { week: 2, day: 3, sets: [3, 4, 3, 3, 5] },
      { week: 3, day: 1, sets: [4, 5, 4, 4, 6] },
    ],
    current: 4,
  },
};
