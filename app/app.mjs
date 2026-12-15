import { courses, font, foliage } from './data.mjs';
import { Ball, clubs, lieAt, lieNames, terrainHeight, ranking, difference, toPar } from './engine.mjs';

const byId = (id) => document.getElementById(id);
const ctx = byId('game').getContext('2d');
const actions = byId('actions');
const status = byId('status');
const form = byId('name-form');
const nameInput = byId('player-name');
const controls = byId('play-controls');
const swing = byId('swing');
const palette = ['#00ff00', '#00c000', '#ffff00', '#00ffff', '#0000ff'];
const shortNames = ['LINKS', 'PARKLAND', 'OLD COURSE'];
const spray = {
  water: [[[5, 10], [10, 10], [6, 9], [9, 9], [7, 8], [8, 8]],
    [[3, 8], [12, 8], [4, 7], [11, 7], [6, 5], [9, 5], [7, 6], [8, 6]],
    [[2, 11], [13, 11], [4, 9], [11, 9], [6, 9], [9, 9], [5, 7], [10, 7]]],
  sand: [[[5, 12], [6, 11], [7, 12], [8, 10], [9, 12], [10, 11], [11, 12]],
    [[3, 11], [4, 9], [6, 8], [7, 10], [8, 7], [10, 8], [11, 10], [12, 11]],
    [[1, 12], [3, 11], [5, 10], [7, 12], [9, 11], [11, 10], [13, 11], [14, 12]]],
};
const storeKey = 'golfer-next-leaderboard-v1';
const maxNameLength = 12;
let screen, course, ball, holeIndex, filter, scores, courseArt;
let dirty = true;
let pointer = null;
let entries = loadEntries();

function allowedNameCharacters(value) {
  return value.replace(/[^a-zA-Z0-9 ]/g, '');
}

function cleanName(value) {
  return allowedNameCharacters(value).trim().slice(0, maxNameLength).trimEnd();
}

function saveEntries(scores) {
  try { localStorage.setItem(storeKey, JSON.stringify(scores)); } catch { /* Keep this session playable. */ }
}

function loadEntries() {
  try {
    const saved = JSON.parse(localStorage.getItem(storeKey) ?? '[]');
    if (!Array.isArray(saved)) return [];
    const cleaned = saved.flatMap((entry) => {
      if (!entry || !Number.isInteger(entry.course) || !courses[entry.course - 1] ||
        !Number.isInteger(entry.strokes) || entry.strokes < 9 || entry.strokes > 891 ||
        typeof entry.name !== 'string') return [];
      const name = cleanName(entry.name);
      return name ? [{ course: entry.course, name, strokes: entry.strokes }] : [];
    });
    if (cleaned.length !== saved.length || cleaned.some((entry, index) => entry.name !== saved[index].name)) {
      saveEntries(cleaned);
    }
    return cleaned;
  } catch {
    return [];
  }
}

function pixelText(message, x, y, color = '#fff', scale = 1) {
  ctx.fillStyle = color;
  for (const char of String(message).toUpperCase()) {
    const rows = font[char] ?? font[' '];
    rows.forEach((bits, row) => {
      for (let col = 0; col < 3; col++) {
        if (bits & (4 >> col)) ctx.fillRect(x + col * scale, y + row * scale, scale, scale);
      }
    });
    x += scale * 4;
  }
}

function header() {
  ctx.fillStyle = '#000';
  ctx.fillRect(0, 0, 256, 192);
  pixelText('THE GOLFER', 8, 9, '#fff', 2);
  pixelText('NEXT', 96, 9, '#00ffff', 2);
  ['#f00', '#ff0', '#0f0', '#0ff', '#00f', '#f0f'].forEach((color, i) => {
    ctx.fillStyle = color;
    ctx.fillRect(8 + i * 40, 28, 40, 1);
  });
}

function makeCourseArt(hole) {
  const layer = document.createElement('canvas');
  layer.width = 256;
  layer.height = 192;
  const art = layer.getContext('2d');
  for (let x = 0; x < 256; x++) {
    const y = terrainHeight(hole, x);
    const lie = lieAt(hole, x);
    art.fillStyle = palette[lie];
    art.fillRect(x, y, 1, 1);
    if (lie === 4) {
      art.fillRect(x, y + 1, 1, 1);
      if ((x & 7) < 6) art.fillRect(x, y + 3, 1, 1);
      if (((x + 3) & 7) < 5) art.fillRect(x, y + 6, 1, 1);
    } else if (lie === 2) {
      const grain = y + 2 + (x & 1);
      art.fillRect(x, grain, 1, 1);
      if ((x & 3) !== 3) art.fillRect(x, grain + 2, 1, 1);
      if (!(x & 3)) art.fillRect(x, grain + 4, 1, 1);
    } else if (!(x & 3)) {
      art.fillRect(x, y + 3, 1, 1);
    }
  }
  for (const tree of hole.trees) drawPlant(art, hole, tree, foliage.tree);
  if (hole.bush) drawPlant(art, hole, hole.bush, foliage.bush);
  const flagY = terrainHeight(hole, hole.cup) - 16;
  art.fillStyle = '#fff';
  art.fillRect(hole.cup, flagY, 1, 16);
  art.fillStyle = '#f00';
  [8, 6, 4, 2, 1].forEach((width, row) => art.fillRect(hole.cup + 1, flagY + row, width, 1));
  return layer;
}

function drawPlant(art, hole, x, bitmap) {
  const top = terrainHeight(hole, x) - bitmap.length;
  bitmap.forEach((row, y) => {
    for (let column = 0; column < row.length; column++) {
      const color = foliage.palette[row[column]];
      if (!color) continue;
      art.fillStyle = color;
      art.fillRect(x - 7 + column, top + y, 1, 1);
    }
  });
}

function drawPlay() {
  ctx.drawImage(courseArt, 0, 0);
  const { pixelX: x, pixelY: y } = ball;
  ctx.fillStyle = '#fff';
  for (let row = 0; row < 5; row++) {
    const trim = row === 0 || row === 4 ? 1 : 0;
    ctx.fillRect(x - 2 + trim, y - 3 + row, 5 - trim * 2, 1);
  }
  if (ball.effect) {
    const { kind, x: impactX, y: impactY, frames } = ball.effect;
    const particles = spray[kind][frames > 10 ? 0 : frames > 5 ? 1 : 2];
    ctx.fillStyle = kind === 'water' ? '#00ffff' : '#ffff00';
    particles.forEach(([dx, dy]) => ctx.fillRect(impactX - 8 + dx, impactY - 12 + dy, 1, 1));
  }
  const totals = roundTotals();
  pixelText(`ROUND ${toPar(totals.strokes - totals.par)}`, 184, 9);
  pixelText(`PAR ${ball.hole.par}  SHOTS ${String(ball.strokes).padStart(2, '0')}`, 184, 17);
  pixelText('O/P AIM   HIT BALL SPACE   C CLUB   R RESET', 8, 33);
  pixelText(`WIND ${ball.hole.wind ? (ball.hole.wind > 0 ? '>' : '<') : '-'}   HOLE ${holeIndex + 1}`, 184, 33);
  pixelText(course.title, 8, 41, '#00ff00');
  pixelText(`CLUB ${clubs[ball.club]}`, 8, 49);
  pixelText(ball.wet ? 'WATER! +1  BALL DROPPED' : ball.treeHit ? 'TREE HIT / BALL DROPPED' :
    ball.bushHit ? 'BUSH HIT / BALL STOPPED' :
    `${ball.putt ? 'PUTT ' : 'PITCH'}   AIM ${ball.direction > 0 ? '>' : '<'}`, 8, 161, '#00ffff');
  pixelText(`LIE ${lieNames[ball.lie]}`, 120, 161, '#00ffff');
  ctx.fillStyle = '#00ff00';
  const filled = Math.floor(25 * ball.power / ball.limit);
  for (let cell = 0; cell < 25; cell++) {
    const left = 24 + 8 * cell;
    ctx.fillRect(left, 176, 8, 4);
    if (cell >= filled) ctx.clearRect(left + 1, 177, 6, 2);
  }
}

function roundTotals() {
  return {
    strokes: scores.reduce((a, b) => a + b, 0),
    par: course.holes.slice(0, scores.length).reduce((sum, hole) => sum + hole.par, 0),
  };
}

function holeGrade(delta) {
  if (delta === 0) return 'PAR EVEN';
  return ({ '-4': 'CONDOR -4', '-3': 'ALBATROSS -3', '-2': 'EAGLE -2', '-1': 'BIRDIE -1',
    1: 'BOGEY +1', 2: 'DOUBLE BOGEY +2' })[delta] ?? `OVER PAR ${toPar(delta)}`;
}

function drawCard() {
  pixelText(course.title, 24, 33);
  pixelText('SCORECARD', 24, 49);
  pixelText(holeGrade(scores.at(-1) - ball.hole.par), 120, 49);
  pixelText('HOLE     PAR    SHOTS   +/-', 24, 57);
  course.holes.forEach((hole, i) => {
    const y = 65 + i * 8;
    const value = scores[i];
    pixelText(i + 1, 32, y);
    pixelText(hole.par, 60, y);
    pixelText(value ?? '-', 88, y);
    pixelText(value === undefined ? '-' : toPar(value - hole.par), 120, y);
  });
  const totals = roundTotals();
  pixelText('TOTAL', 24, 145);
  pixelText(totals.par, 60, 145);
  pixelText(totals.strokes, 88, 145);
  pixelText(toPar(totals.strokes - totals.par), 120, 145);
  pixelText(scores.length === 9 ? 'ENTER SAVE SCORE   R NEW ROUND   M COURSES' :
    'N NEXT HOLE   R RESTART ROUND   M COURSES', 24, 161, '#00ffff');
}

function drawLeaders() {
  pixelText('LEADERBOARD / WEB EDITION', 16, 49);
  pixelText(filter ? courses[filter - 1].title : 'OVERALL', 16, 65);
  pixelText('RANK  NAME             SHOTS   +/-    COURSE', 16, 81);
  ranking(entries, filter).forEach((entry, i) => {
    const y = 97 + 8 * i;
    pixelText(i + 1, 20, y);
    pixelText(entry.name, 40, y);
    pixelText(entry.strokes, 108, y);
    pixelText(toPar(difference(entry)), 140, y);
    pixelText(shortNames[entry.course - 1], 168, y);
  });
  pixelText('0 OVERALL   1 LINKS   2 PARKLAND   3 OLD COURSE', 16, 153);
  pixelText('M HOME', 16, 169);
}

function draw() {
  header();
  if (screen === 'play') drawPlay();
  if (screen === 'card') drawCard();
  if (screen === 'leaders') drawLeaders();
  if (screen === 'name') pixelText('SAVE COMPLETED ROUND / UP TO 12 CHARACTERS', 24, 57);
  if (screen === 'home') {
    pixelText('CHOOSE A 9-HOLE COURSE', 16, 49);
    courses.forEach((option, i) => {
      pixelText(`${option.id}  ${option.title}`, 16, 73 + 32 * i);
      pixelText(option.detail, 24, 81 + 32 * i);
    });
    pixelText('L  LEADERBOARD', 16, 169);
  }
}

function button(label, key, x, y, width, height) {
  const target = document.createElement('button');
  target.className = 'hotspot';
  target.type = 'button';
  target.setAttribute('aria-label', label);
  target.style.cssText = `left:${x / 2.56}%;top:${y / 1.92}%;width:${width / 2.56}%;height:${height / 1.92}%`;
  target.addEventListener('click', () => navigate(key));
  actions.append(target);
}

function describe() {
  if (screen !== 'play') return;
  byId('club').disabled = ball.putt || ball.state !== 'ready';
  const strokes = `${ball.strokes} ${ball.strokes === 1 ? 'stroke' : 'strokes'}`;
  status.textContent = ball.wet ? `Water. One penalty stroke. Ball dropped. ${strokes}.` :
    ball.treeHit ? `Tree hit. Ball dropped beneath the canopy. ${strokes}.` :
    ball.bushHit ? `Bush hit. Ball stopped. ${strokes}.` :
    `Hole ${holeIndex + 1}, par ${ball.hole.par}. ${strokes}. ${lieNames[ball.lie]}. ${clubs[ball.club]}. Aim ${ball.direction < 0 ? 'left' : 'right'}.`;
}

function show(next) {
  screen = next;
  actions.replaceChildren();
  controls.hidden = screen !== 'play';
  form.hidden = screen !== 'name';
  swing.classList.remove('charging');
  const hints = byId('hints');
  if (screen === 'home') {
    courses.forEach((item, i) => button(item.title, String(item.id), 12, 68 + 32 * i, 225, 23));
    button('Leaderboard', 'l', 12, 164, 90, 15);
    hints.textContent = '1–3 Choose course · L Leaderboard';
    status.textContent = 'Choose a nine-hole course or open the leaderboard.';
  } else if (screen === 'play') {
    hints.textContent = 'Hold Space to charge and release to hit the ball. O/P aim. C changes club.';
    describe();
  } else if (screen === 'card') {
    const complete = scores.length === 9;
    button(complete ? 'Enter name and save score' : 'Next hole', complete ? 'enter' : 'n', 20, 155, 73, 18);
    button('New round', 'r', 94, 155, 59, 18);
    button('Course menu', 'm', 154, 155, 58, 18);
    const totals = roundTotals();
    status.textContent = `Scorecard. ${scores.length} ${scores.length === 1 ? 'hole' : 'holes'}. ${totals.strokes} ${totals.strokes === 1 ? 'stroke' : 'strokes'}, par ${totals.par}.`;
    hints.textContent = complete ? 'Enter Save score · R New round · M Courses' : 'N Next hole · R Restart round · M Courses';
  } else if (screen === 'leaders') {
    ['Overall', 'Ayrshire and the Links', 'Parkland', 'The Old Course'].forEach((label, i) => {
      button(label, String(i), [12, 59, 102, 155][i], 147, [46, 42, 52, 74][i], 17);
    });
    button('Home menu', 'm', 12, 164, 55, 15);
    const rows = ranking(entries, filter);
    status.textContent = rows.map((entry, i) => `${i + 1}. ${entry.name}, ${entry.strokes} strokes, ${toPar(difference(entry))}.`).join(' ');
    hints.textContent = '0 Overall · 1–3 Course boards · M Home';
  } else {
    hints.textContent = 'Enter Save score · Escape Back';
    nameInput.value = '';
    nameInput.setCustomValidity('');
    nameInput.focus();
  }
  if (screen !== 'name') byId('screen').focus({ preventScroll: true });
  dirty = true;
}

function beginHole() {
  ball = new Ball(course.holes[holeIndex]);
  courseArt = makeCourseArt(ball.hole);
  show('play');
}

function beginRound(selected) {
  course = selected;
  holeIndex = 0;
  scores = [];
  beginHole();
}

function showLeaders(id) {
  filter = id;
  show('leaders');
}

function aim(direction) {
  if (screen !== 'play' || ball.state !== 'ready') return;
  if (ball.direction !== direction) {
    ball.direction = direction;
    dirty = true;
    describe();
  }
}

function navigate(key) {
  if (screen === 'home') {
    if (key === 'l') showLeaders(0);
    else if (/^[1-3]$/.test(key)) beginRound(courses[Number(key) - 1]);
  } else if (screen === 'leaders') {
    if (key === 'm' || key === 'escape') show('home');
    else if (/^[0-3]$/.test(key)) showLeaders(Number(key));
  } else if (screen === 'card') {
    if (key === 'm') show('home');
    else if (key === 'r') beginRound(course);
    else if (key === 'n' && scores.length < 9) {
      holeIndex++;
      beginHole();
    } else if (key === 'enter' && scores.length === 9) show('name');
  } else if (screen === 'play') {
    if (key === 'r') beginHole();
    else if (key === 'c') {
      ball.cycleClub();
      dirty = true;
      describe();
    }
    else if (key === 'o' || key === 'arrowleft') aim(-1);
    else if (key === 'p' || key === 'arrowright') aim(1);
  }
}

function charge() {
  if (screen !== 'play' || ball.state !== 'ready' || ball.held) return;
  ball.charge();
  swing.classList.add('charging');
  dirty = true;
}

function release() {
  if (screen !== 'play' || !ball.held) return;
  ball.strike();
  byId('club').disabled = true;
  swing.classList.remove('charging');
  dirty = true;
}

function cancel() {
  pointer = null;
  if (screen === 'play' && ball.held) {
    ball.cancelCharge();
    swing.classList.remove('charging');
    dirty = true;
  }
}

document.addEventListener('keydown', (event) => {
  if (event.metaKey || event.ctrlKey || event.altKey) return;
  const key = event.key.toLowerCase();
  if (screen === 'name') {
    if (key === 'escape') show('card');
    return;
  }
  if (event.target.closest('button') && (key === 'enter' || key === ' ')) return;
  if (screen === 'play' && key === ' ') {
    event.preventDefault();
    if (!event.repeat) charge();
    return;
  }
  if (['arrowleft', 'arrowright'].includes(key) && screen === 'play') event.preventDefault();
  if (!event.repeat) navigate(key);
});
document.addEventListener('keyup', (event) => {
  if (event.key === ' ' && pointer === null) release();
});
window.addEventListener('blur', cancel);
for (const [id, key] of [['aim-left', 'o'], ['aim-right', 'p'], ['club', 'c']]) {
  byId(id).addEventListener('click', () => {
    navigate(key);
    byId('screen').focus({ preventScroll: true });
  });
}
byId('reset').addEventListener('click', beginHole);
swing.addEventListener('pointerdown', (event) => {
  if (event.button !== 0 || pointer !== null || ball.held) return;
  event.preventDefault();
  pointer = event.pointerId;
  swing.setPointerCapture(pointer);
  charge();
});
swing.addEventListener('pointerup', (event) => {
  if (pointer !== event.pointerId) return;
  pointer = null;
  release();
});
swing.addEventListener('pointercancel', cancel);
swing.addEventListener('lostpointercapture', (event) => {
  if (pointer === event.pointerId) cancel();
});
// Keyboard users can also focus the Hit Ball button.
swing.addEventListener('keydown', (event) => {
  if (event.key === ' ' || event.key === 'Enter') {
    event.preventDefault();
    if (!event.repeat) charge();
  }
});
swing.addEventListener('keyup', (event) => {
  if (event.key === ' ' || event.key === 'Enter') release();
});
swing.addEventListener('blur', cancel);

form.addEventListener('submit', (event) => {
  event.preventDefault();
  const name = cleanName(nameInput.value);
  if (!name) {
    nameInput.setCustomValidity('Enter a name using A–Z, 0–9, or spaces.');
    nameInput.reportValidity();
    return;
  }
  entries.push({ course: course.id, name, strokes: roundTotals().strokes });
  saveEntries(entries);
  showLeaders(course.id);
});
function filterNameInput() {
  nameInput.setCustomValidity('');
  const value = nameInput.value;
  const filtered = allowedNameCharacters(value).trimStart().slice(0, maxNameLength);
  if (filtered === value) return;
  const caret = allowedNameCharacters(value.slice(0, nameInput.selectionStart)).trimStart().length;
  nameInput.value = filtered;
  nameInput.setSelectionRange(caret, caret);
}

nameInput.addEventListener('input', (event) => {
  if (!event.isComposing) filterNameInput();
});
nameInput.addEventListener('compositionend', filterNameInput);
byId('cancel-name').addEventListener('click', () => show('card'));

let previous = performance.now();
let remainder = 0;
function frame(now) {
  remainder += Math.min(now - previous, 100);
  previous = now;
  while (remainder >= 20) {
    remainder -= 20;
    if (screen !== 'play') continue;
    const before = ball.state;
    if (before !== 'ready' || ball.held || ball.effect) dirty = true;
    ball.tick();
    if (ball.state === 'holed') {
      scores.push(ball.strokes);
      show('card');
    } else if (ball.state === 'ready' && before !== 'ready') {
      describe();
    }
  }
  if (dirty) {
    draw();
    dirty = false;
  }
  requestAnimationFrame(frame);
}
show('home');
requestAnimationFrame(frame);
