import assert from 'node:assert/strict';

const worlds = [
  { power: 1e6, training: 230, egg: 450, balls: [230, 3400, 6800, 12000], fee: 230000 },
  { power: 8e6, training: 1200, egg: 10000, balls: [5800, 20400, 40800, 73400], fee: 2100000 },
  { power: 64e6, training: 7104, egg: 60000, balls: [34400, 122400, 244800, 440000], fee: 17600000 },
  { power: 512e6, training: 44032, egg: 360000, balls: [205600, 734400, 1472000, 2648000], fee: 136000000 },
  { power: 4096e6, training: 249856, egg: 2160000, balls: [1233600, 4400000, 8816000, 15872000], fee: 960000000 },
];
const ballMultipliers = [1.15, 1.30, 1.47, 1.65];
const rarityBonuses = [0.24, 0.42, 0.65, 0.95, 1.08];
const cutoffs = [0.5995, 0.8495, 0.9695, 0.9995, 1];
const shoppingMilestones = [0.25, 0.40, 0.55, 0.70, 0.80];

function randomFrom(seed) {
  return () => {
    seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
    return seed / 4294967296;
  };
}

function run(random, options = {}) {
  const {
    mode = 'random', timing = 1, trainingSeconds = 20, kicks = 3,
    doublePower = 1, doubleWins = 1, eggCap = 13, ballCap = 4,
  } = options;
  let power = 20000;
  let wallet = 0;
  let previousTeam = [];
  let previousBall = 1;
  const times = [];

  for (const [index, world] of worlds.entries()) {
    const affinity = 1 + index / 10;
    const commonBonus = rarityBonuses[0] * affinity;
    const petBonuses = [];
    let eggsBought = 0;
    let ballIndex = -1;
    let localEarned = 0;
    let reachedExit = false;

    for (let minute = 1; minute <= 3000; minute++) {
      if (ballIndex === -1 && ballCap > 0 && wallet >= world.balls[0]) {
        ballIndex = 0;
        wallet -= world.balls[ballIndex];
      }

      const batches = shoppingMilestones.filter((threshold) => power >= threshold * world.power).length;
      const plannedEggs = Math.min(eggCap, 3 + 2 * batches);
      while (eggsBought < plannedEggs && wallet >= world.egg) {
        wallet -= world.egg;
        eggsBought++;
        const roll = random();
        const rolledTier = cutoffs.findIndex((cutoff) => roll < cutoff);
        const tier = { common: 0, direct: 0, legendary: 3 }[mode] ?? rolledTier;
        petBonuses.push(rarityBonuses[tier] * affinity);
        if (eggsBought === 12 && mode !== 'common') {
          petBonuses.push(rarityBonuses[1] * affinity);
        }
      }

      if (eggsBought >= 3 || eggCap === 0) {
        while (ballIndex < ballCap - 1 && wallet >= world.balls[ballIndex + 1]) {
          ballIndex++;
          wallet -= world.balls[ballIndex];
        }
      }

      // The comparison route fuses once when it has eight Common copies.
      const localTeam = [...petBonuses];
      if (localTeam.filter((value) => value === commonBonus).length >= 8) {
        for (let copy = 0; copy < 5; copy++) {
          localTeam.splice(localTeam.indexOf(commonBonus), 1);
        }
        localTeam.push(1.25 * commonBonus);
      }
      const team = localTeam.concat(previousTeam.map((value) => value * 0.25))
        .sort((left, right) => right - left).slice(0, 3);
      const teamFactor = 1 + Math.min(1.8, team.reduce((total, value) => total + value, 0));
      power += Math.floor(world.training * trainingSeconds * teamFactor * doublePower);

      const distance = Math.max(60, Math.floor(18000 * Math.min(1, (power * timing / world.power) ** 0.65)));
      const ball = ballIndex >= 0 ? ballMultipliers[ballIndex] : 1 + 0.2 * (previousBall - 1);
      const baseReward = Math.floor(distance * 0.05 * 6 ** index * ball);
      wallet += kicks * Math.max(1, Math.floor(baseReward * doubleWins));
      localEarned += kicks * baseReward;

      if (power >= 0.85 * world.power && distance >= 15300 && wallet >= world.fee && localEarned >= world.fee) {
        wallet -= world.fee;
        times.push(minute);
        previousTeam = team;
        previousBall = ball;
        reachedExit = true;
        break;
      }
    }
    assert.ok(reachedExit, `World ${index + 1} did not finish`);
  }
  return times;
}

function summarize(count, options) {
  const random = randomFrom(20261127);
  const runs = Array.from({ length: count }, () => run(random, options));
  return Array.from({ length: 7 }, (_, index) => {
    const values = runs.map((runTimes) => index < 5
      ? runTimes[index]
      : runTimes.slice(0, index === 5 ? 4 : 5).reduce((sum, value) => sum + value, 0));
    values.sort((left, right) => left - right);
    const mean = Number((values.reduce((sum, value) => sum + value, 0) / count).toFixed(1));
    const percentile = (probability) => values[Math.ceil(count * probability) - 1];
    return { mean, p10: percentile(0.1), p50: percentile(0.5), p90: percentile(0.9) };
  });
}

const base = summarize(5000);
assert.deepEqual(base.map(({ p50 }) => p50), [99, 131, 173, 217, 265, 621, 888]);
assert.ok(base[5].p10 >= 600 && base[5].p90 <= 900);
const scenarios = {
  base,
  lowerActivity: summarize(1000, { timing: 0.92, trainingSeconds: 17, kicks: 2 }),
  higherActivity: summarize(1000, { timing: 1.2, trainingSeconds: 23 }),
  bothPasses: summarize(1000, { doublePower: 2, doubleWins: 2 }),
  onlyThreeEggs: summarize(1000, { eggCap: 3 }),
  noBallPurchases: summarize(1000, { ballCap: 0 }),
};

console.log(JSON.stringify({
  rows: ['World 1', 'World 2', 'World 3', 'World 4', 'World 5', 'Enter World 5', 'Complete World 5'],
  scenarios,
  commonWithoutVoucher: run(randomFrom(1), { mode: 'common' }),
  deterministicShop: run(randomFrom(1), { mode: 'direct' }),
  legendaryOnly: run(randomFrom(1), { mode: 'legendary' }),
  noEggPurchases: run(randomFrom(1), { eggCap: 0 }),
}, null, 2));
