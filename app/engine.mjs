import { courses, heights, rivals, treeHeight, treeShape, bushShape } from './data.mjs';

export const lieNames = ['FAIRWAY', 'ROUGH', 'BUNKER', 'GREEN', 'WATER'];
export const clubs = ['DRIVER', 'WEDGE', 'SAND WEDGE', 'PUTTER'];
const drag = [18, 32, 44, 5];

export function lieAt(hole, x) {
  return hole.spans.find(([start, end]) => x >= start && x < end)?.[2] ?? 0;
}

export function terrainHeight(hole, x) {
  if (lieAt(hole, x) === 4) return hole.waterLevel;
  const map = heights[hole.profile];
  const index = x >> 3;
  return map[index] + (((map[index + 1] - map[index]) * (x & 7)) >> 3);
}

function brake(velocity, friction) {
  return Math.sign(velocity) * Math.min(512, Math.max(0, Math.abs(velocity) - friction));
}

export class Ball {
  constructor(hole) {
    this.hole = hole;
    this.x = hole.tee << 8;
    this.snap();
    this.aimAtFlag();
  }

  state = 'ready';
  strokes = 0;
  power = 0;
  held = false;
  penalty = null;
  treeHit = false;
  bushHit = false;
  selectedClub = 0;
  vx = 0;
  vy = 0;

  get pixelX() { return this.x >> 8; }
  get pixelY() { return this.y >> 8; }
  get lie() { return lieAt(this.hole, this.pixelX); }
  get putt() { return this.lie === 3; }
  get limit() { return this.putt ? 150 : 100; }
  get club() { return this.putt ? 3 : this.selectedClub; }

  cycleClub() {
    if (this.state === 'ready' && !this.putt) this.selectedClub = (this.selectedClub + 1) % 3;
  }

  aimAtFlag() {
    this.direction = this.pixelX > this.hole.cup ? -1 : 1;
  }

  snap() {
    this.y = (terrainHeight(this.hole, this.pixelX) - 2) << 8;
  }

  charge() {
    if (this.state === 'ready') this.held = true;
  }

  cancelCharge() {
    this.held = false;
    this.power = 0;
  }

  strike() {
    if (!this.held || this.state !== 'ready') return;
    const power = Math.max(1, this.power);
    this.cancelCharge();
    this.previousX = this.x;
    this.strokes = Math.min(99, this.strokes + 1);
    this.penalty = null;
    this.treeHit = false;
    this.bushHit = false;
    this.carryTarget = null;
    this.carryCapped = false;
    this.shotPower = power;
    this.backspin = false;
    if (this.putt) {
      const doubled = power * 2;
      this.vx = (doubled - (doubled >> 3) + 52) * this.direction;
      this.state = 'rolling';
      return;
    }
    const launch = power * 4 + 100;
    const lie = this.lie;
    let horizontal = launch;
    let vertical = launch;
    if (this.club === 2) {
      horizontal >>= 1;
      horizontal = lie === 2 ? horizontal >> 1 : horizontal - (horizontal >> 2);
      horizontal += horizontal >> 3;
      vertical += 130;
      const limit = lie === 2 ? 60 : 100;
      this.carryTarget = this.pixelX + limit * this.direction;
    } else {
      if (this.club === 0) {
        horizontal *= 2;
        vertical -= vertical >> 2;
        if (lie === 2) {
          horizontal >>= 1;
          vertical >>= 1;
        }
      } else if (lie === 2) vertical -= vertical >> 2;
      if (lie === 1) horizontal -= horizontal >> 2;
      if (lie === 2) horizontal >>= 1;
    }
    if (this.hole.par >= 4) horizontal >>= 1;
    if (this.hole.par >= 5) horizontal -= horizontal >> 2;
    if (this.club === 2) horizontal += Math.floor(horizontal / 10);
    this.vx = horizontal * this.direction;
    this.vy = 10 - vertical;
    this.state = 'airborne';
  }

  drop(penalty) {
    if (penalty === 'water') this.impact('water');
    this.strokes = Math.min(99, this.strokes + 1);
    this.x = this.previousX;
    this.snap();
    this.penalty = penalty;
    this.aimAtFlag();
    this.state = 'ready';
  }

  stop() {
    if (this.lie === 2) {
      this.selectedClub = 2;
      this.impact('sand');
    }
    this.aimAtFlag();
    this.state = 'ready';
  }

  tick() {
    if (this.effect && --this.effect.frames === 0) this.effect = null;
    if (this.state === 'ready') {
      if (this.held) this.power = Math.min(this.limit, this.power + 1);
      return;
    }
    if (this.state === 'holed') return;
    if (this.state === 'airborne' && !this.treeHit && !this.bushHit) this.vx += this.hole.wind;
    this.x += this.vx;
    if (this.carryTarget !== null &&
        (this.pixelX - this.carryTarget) * this.direction > 0) {
      this.x = this.carryTarget << 8;
      this.vx = 0;
      this.carryCapped = true;
    }
    if (this.pixelX < 0 || this.pixelX >= 256) {
      this.drop('out-of-bounds');
      return;
    }
    if (this.state === 'rolling') {
      this.roll();
      return;
    }
    this.vy += 11;
    this.y = (this.y + this.vy) & 0xffff;
    if (!this.treeHit && !this.bushHit) {
      this.treeHit = this.hole.trees.some((tree) => this.meetsCanopy(tree));
      this.bushHit = !this.treeHit && this.nearBush() &&
        this.pixelY - 1 >= terrainHeight(this.hole, this.hole.bush) - bushShape.length &&
        this.pixelY - 1 < terrainHeight(this.hole, this.hole.bush);
      if (this.treeHit || this.bushHit) {
        this.vx = 0;
        this.vy = 48;
        return;
      }
    }
    if (this.pixelY <= terrainHeight(this.hole, this.pixelX) - 2) return;
    this.snap();
    const lie = this.lie;
    if (lie === 4) {
      this.drop('water');
      return;
    }
    if (!this.treeHit && !this.bushHit) {
      if (this.selectedClub === 2 && this.shotPower >= 95 && lie !== 3) {
        this.vx = 0;
        this.stop();
        return;
      }
      if (this.selectedClub === 1 && this.shotPower === 100 && lie === 3) {
        this.vx = -104 * this.direction;
        this.backspin = true;
        this.state = 'rolling';
        return;
      }
    }
    const impact = this.vy & 0xffff;
    if (lie === 2) this.impact('sand');
    if (lie === 2 || lie === 3 || this.treeHit || this.bushHit || impact < (lie === 1 ? 350 : 230)) {
      // Wedges lose more forward speed on landing. Gravity still acts on the roll.
      this.vx >>= 1;
      if (this.selectedClub === 1) this.vx -= this.vx >> 2;
      else if (this.selectedClub === 2) this.vx >>= 1;
      this.state = 'rolling';
    } else {
      this.vy = -(impact >> 2);
    }
  }

  nearBush() {
    const bush = this.hole.bush;
    return bush && Math.abs(this.pixelX - bush) <= 5 && Math.abs((this.previousX >> 8) - bush) > 5;
  }

  impact(kind) {
    this.effect = { kind, x: this.pixelX, y: terrainHeight(this.hole, this.pixelX), frames: 16 };
  }

  meetsCanopy(tree) {
    const sideways = Math.abs(this.pixelX - tree);
    if (sideways > 5 || Math.abs((this.previousX >> 8) - tree) <= 5) return false;
    const row = this.pixelY - 1 + treeHeight - terrainHeight(this.hole, tree);
    return row >= 0 && row < treeShape.length && sideways <= treeShape[row] + 1;
  }

  roll() {
    const lie = this.lie;
    if (lie === 4) {
      this.drop('water');
      return;
    }
    this.snap();
    if (!this.treeHit && !this.bushHit && this.nearBush()) {
      this.bushHit = true;
      this.vx = 0;
      this.stop();
      return;
    }
    if (Math.abs(this.pixelX - this.hole.cup) <= 1 && Math.abs(this.vx) < 176) {
      this.state = 'holed';
      return;
    }
    const ahead = terrainHeight(this.hole, Math.min(255, this.pixelX + 4));
    const behind = terrainHeight(this.hole, Math.max(0, this.pixelX - 4));
    // Landing spin gives a short reverse roll driven by friction alone.
    const slope = this.backspin ? 0 : (ahead - behind) * 5;
    this.vx = this.carryCapped ? 0 : brake(this.vx + slope, drag[lie]) || brake(slope, drag[lie]);
    if (!this.vx) this.stop();
  }
}

export const toPar = (delta) => delta ? (delta > 0 ? '+' : '') + delta : 'E';
export const difference = ({ course, strokes }) => strokes - courses[course - 1].par;

export function ranking(entries, course = 0) {
  return [...rivals, ...entries]
    .filter((entry) => !course || entry.course === course)
    .sort((a, b) => difference(a) - difference(b))
    .slice(0, 5);
}
