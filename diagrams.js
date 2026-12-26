// Teaching diagrams. Each entry returns the inside of an SVG with a 320-wide viewBox.
// Classes: s = line, k = accent line, f = pale fill, F = accent fill, g = muted text, w = white text
const Diagrams = (() => {
  const t = (x, y, s, a = 'middle', c = '') => `<text x="${x}" y="${y}" text-anchor="${a}" class="${c}">${s}</text>`;
  const b = (x, y, w, h, s = '', c = 'f') => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="4" class="${c}"/>` +
    String(s).split('\n').map((q, i, a) => q ? t(x + w / 2, y + h / 2 + 4.5 + (i - (a.length - 1) / 2) * 15, q, 'middle', c === 'F' ? 'w' : '') : '').join('');
  const l = (p, c = 's') => `<path d="M${p}" class="${c}"/>`;
  const a = (p, c = 's') => `<path d="M${p}" class="${c}" marker-end="url(#${c === 'k' ? 'ak' : 'ah'})"/>`;
  const d = (x, y, c = 'F') => `<circle cx="${x}" cy="${y}" r="4" class="${c}"/>`;
  // digital waveform from a string of 0 and 1
  const w = (x, y, bits, st, h = 18, c = 's') => {
    let p = `${x} ${y - (bits[0] === '1' ? h : 0)}`, X = x;
    [...bits].forEach((v, i) => { if (i && v !== bits[i - 1]) p += `V${y - (v === '1' ? h : 0)}`; X += st; p += `H${X}`; });
    return l(p, c);
  };
  const ff = (x, y, n = 'FF', c = 'f') => b(x, y, 40, 46, n, c) + l(`${x + 14} ${y + 46}l6 -8l6 8`);
  const nm = (x, y, p) => l(`${x} ${y}v14h-12v20h12v14`) + l(`${x - 17} ${y + 12}v24`, 'k') + (p ? `<circle cx="${x - 21}" cy="${y + 24}" r="3.5" class="s"/>` : '');
  const bus = (x, y, wd, s, c = 'f') => `<path d="M${x} ${y}l6 -10h${wd - 12}l6 10l-6 10h-${wd - 12}z" class="${c}"/>` + t(x + wd / 2, y + 4.5, s, 'middle', c === 'F' ? 'w' : '');

  const D = {
    flow: [150, () => [['Spec', 'RTL', 'Verify', 'Synthesis'], ['Floorplan', 'Place', 'Clock', 'Route']].map((r, j) =>
      r.map((s, i) => b(2 + i * 83, 8 + j * 58, 67, 34, s, j ? 'f' : 'F') + (i < 3 ? a(`${70 + i * 83} ${25 + j * 58}h13`) : '')).join('')).join('')
      + a('284 43v11H36v10') + b(84, 118, 152, 28, 'Sign-off, tapeout', 'F') + a('284 101v31H239')],
    mosfet: [150, () => t(80, 16, 'NMOS') + t(240, 16, 'PMOS') + nm(90, 30) + nm(250, 30, 1) + l('40 54h33') + l('200 54h26')
      + t(36, 58, 'G', 'end') + t(196, 58, 'G', 'end') + t(104, 40, 'D', 'start') + t(104, 78, 'S', 'start') + t(264, 40, 'S', 'start') + t(264, 78, 'D', 'start')
      + t(80, 112, 'gate 1 = on') + t(240, 112, 'gate 0 = on') + t(80, 132, 'pulls to 0', 'middle', 'g') + t(240, 132, 'pulls to 1', 'middle', 'g')],
    inverter: [160, () => t(170, 16, 'VDD') + l('150 22h40') + l('170 22v8') + nm(170, 30, 1) + l('170 78v8') + nm(170, 86) + l('170 134v8') + l('150 142h40') + t(200, 154, 'GND', 'start')
      + l('145 54h-25v56h33') + l('120 82H84') + t(78, 86, 'A', 'end') + l('170 82h50') + t(226, 86, 'Y = not A', 'start')],
    nand: [190, () => t(165, 14, 'VDD') + l('100 20h130') + l('130 20v8') + l('210 20v8') + nm(130, 28, 1) + nm(210, 28, 1) + l('130 76v6h80v-6') + t(100, 56, 'A', 'end') + t(182, 56, 'B', 'end')
      + l('170 82v6') + nm(170, 88) + nm(170, 134) + t(146, 116, 'A', 'end') + t(146, 162, 'B', 'end') + l('155 182h30') + l('170 82h70') + t(246, 86, 'Y', 'start') + t(222, 118, 'series', 'start', 'g') + t(236, 56, 'parallel', 'start', 'g')],
    rows: [130, () => [0, 1, 2].map(r => l(`10 ${14 + r * 36}H310`, 'k') + [[40, 'INV'], [80, 'NAND'], [60, 'BUF'], [100, 'DFF']].map((c, i, q) => {
      const o = r === 1 ? [3, 0, 2, 1] : r === 2 ? [2, 1, 3, 0] : [0, 1, 2, 3]; let x = 14; for (let j = 0; j < i; j++) x += q[o[j]][0] + 3; const z = q[o[i]]; return b(x, 17 + r * 36, z[0], 30, z[1], (i + r) % 3 ? 'f' : 'F');
    }).join('')).join('') + l('10 122H310', 'k')],
    mux: [120, () => `<path d="M130 14l50 20v50l-50 20z" class="f"/>` + l('80 38h50') + l('80 80h50') + a('180 59h52') + l('155 116v-22', 'k') + t(74, 42, 'a', 'end') + t(74, 84, 'b', 'end') + t(140, 43, '0', 'start') + t(140, 85, '1', 'start') + t(240, 63, 'y', 'start') + t(163, 116, 's', 'start')],
    latchflop: [150, () => [['clk', '00110011001100', 0], ['D', '01110001100111', 1], ['latch', '00110001000100', 2], ['flop', '00111100001111', 3]].map(r => {
      const y = 30 + r[2] * 36; const q = r[2] === 2 ? '00110000001100' : r[2] === 3 ? '00111111000011'.slice(0, 14) : r[1]; return t(44, y - 4, r[0], 'end') + w(52, y, r[2] < 2 ? r[1] : sim(r[2] - 2), 18, 18, r[2] < 2 ? 's' : 'k');
    }).join('')],
    fsm: [162, () => [[40, 'S0'], [120, 'got 1'], [200, 'got 10'], [280, '101']].map((s, i) => `<circle cx="${s[0]}" cy="70" r="27" class="${i === 3 ? 'F' : 'f'}"/>` + t(s[0], 74.5, s[1], 'middle', i === 3 ? 'w' : '')).join('')
      + [67, 147, 227].map((x, i) => a(`${x} 70h25`) + t(x + 12, 62, [1, 0, 1][i])).join('') + a('268 95Q238 128 212 97', 'k') + t(240, 134, '0') + a('188 45Q120 2 50 43') + t(120, 16, '0') + t(160, 154, 'a 1 at got 1 or 101 goes to got 1', 'middle', 'g')],
    rstsync: [130, () => t(48, 40, '1', 'end') + l('54 36h26') + ff(80, 20) + l('120 36h40') + ff(160, 20) + a('200 36h52') + t(256, 40, 'rst_n', 'start') + l('48 104h144v-31') + l('112 104v-31') + `<circle cx="112" cy="70" r="3.5" class="s"/><circle cx="192" cy="70" r="3.5" class="s"/>` + t(2, 108, 'arst_n', 'start') + t(140, 124, 'clears both at once', 'middle', 'g')],
    pipeline: [130, () => t(4, 16, 'cycle', 'start', 'g') + [1, 2, 3, 4, 5].map((c, i) => t(80 + i * 52, 16, c, 'middle', 'g')).join('') + ['A', 'B', 'C'].map((n, r) => t(20, 45 + r * 34, n) + ['add', 'mul', 'sat'].map((s, i) => b(56 + (i + r) * 52, 26 + r * 34, 48, 28, s, ['F', 'f', 'f2'][i])).join('')).join('')],
    handshake: [140, () => t(48, 26, 'clk', 'end') + w(56, 30, '0101010101', 25) + t(48, 60, 'valid', 'end') + w(62, 64, '0111111000', 25) + t(48, 94, 'ready', 'end') + w(62, 98, '0000011000', 25) + t(48, 126, 'data', 'end') + bus(87, 122, 150, 'D0', 'F') + l('231 8v106', 'k dash') + t(246, 85, 'transfer', 'start', 'g')],
    setuphold: [140, () => t(40, 40, 'clk', 'end') + l('50 44h105v-26h100v26h50') + b(105, 62, 50, 50, '', 'F') + b(155, 62, 40, 50, '', 'f2') + t(130, 91, 'setup', 'middle', 'w') + t(175, 91, 'hold') + l('155 14v106', 'k dash') + t(40, 91, 'D', 'end') + l('50 70h35l12 32h208') + l('50 102h35l12 -32h208') + t(155, 134, 'D must not change here', 'middle', 'g')],
    skew: [140, () => a('8 70h46') + b(56, 56, 44, 28, 'root', 'F') + l('100 70h20v-36h20') + l('120 70v36h20') + b(140, 20, 40, 28, 'buf') + b(140, 92, 40, 28, 'buf') + a('180 34h50') + a('180 106h20') + b(200, 92, 24, 28, '') + a('224 106h20') + b(232, 14, 84, 40, 'FF1\n0.30 ns') + b(246, 86, 70, 40, 'FF2\n0.35') + t(160, 74, 'skew = 0.05 ns', 'start')],
    paths: [150, () => b(50, 6, 220, 116, '', 'o') + ff(92, 16) + ff(192, 16) + a('8 32h82') + a('132 32h58') + a('232 32h82') + b(146, 22, 32, 20, '', 'F') + a('8 100h304', 'k') + t(70, 26, '1') + t(161, 57, '2') + t(288, 26, '3') + t(161, 94, '4') + t(160, 142, '1 in2reg, 2 reg2reg, 3 reg2out, 4 in2out', 'middle', 'g')],
    mcp: [140, () => t(40, 32, 'clk', 'end') + w(48, 36, '0101010', 38) + ['launch', '', 'setup: 2'].map((s, i) => d(86 + i * 76, 18, i === 1 ? 'f' : 'F') + (s ? t(86 + i * 76, 58, s) : '')).join('') + a('86 74H232', 'k') + t(160, 92, 'data has two cycles') + a('86 106h74') + t(170, 110, 'default hold check', 'start', 'g') + t(170, 127, 'hold 1 moves it back', 'start', 'g')],
    cppr: [130, () => a('6 64h26') + b(34, 50, 40, 28, 'buf', 'F') + l('74 64h12') + b(86, 50, 40, 28, 'buf', 'F') + l('126 64h16v-34h16') + l('142 64v34h16') + b(158, 16, 40, 28, 'buf') + b(158, 84, 40, 28, 'buf') + a('198 30h34') + a('198 98h34') + b(234, 14, 80, 32, 'launch') + b(234, 82, 80, 32, 'capture') + t(80, 100, 'shared: cannot be', 'middle', 'g') + t(80, 116, 'fast and slow', 'middle', 'g')],
    crosstalk: [140, () => t(4, 34, 'aggressor', 'start') + l('80 38h70l10 -24h140', 'k') + t(4, 110, 'victim', 'start') + l('80 104h72q8 -26 18 -4t20 4h110') + [110, 170, 230].map(x => l(`${x} 46v14m-8 0h16m-16 6h16m-8 0v14`)).join('') + t(250, 72, 'coupling', 'start', 'g') + t(170, 132, 'a glitch on a quiet wire', 'middle', 'g')],
    borrow: [130, () => t(44, 28, 'clk', 'end') + w(52, 32, '011001100110', 21) + b(73, 48, 42, 26, 'open', 'f2') + b(157, 48, 42, 26, 'open', 'f2') + b(241, 48, 42, 26, 'open', 'f2') + a('73 92H178', 'k') + t(108, 110, 'late, but OK') + a('178 92H262') + t(222, 110, 'less time') + l('157 40v60', 's dash')],
    icg: [130, () => b(80, 14, 70, 50, 'latch\nopen at 0') + l('30 28h50') + t(26, 32, 'en', 'end') + l('30 104h160v-22h20') + l('56 104V52h24') + t(26, 108, 'clk', 'end') + d(56, 104) + l('150 38h42v18h18') + `<path d="M210 48h22a22 22 0 0 1 0 44h-22z" class="F"/>` + t(230, 74, 'AND', 'middle', 'w') + a('254 70h24') + t(284, 74, 'gclk', 'start')],
    sync2: [130, () => ff(20, 24, 'FF') + l('60 40h60') + ff(120, 24, 'FF1', 'F') + l('160 40h40') + ff(200, 24, 'FF2') + a('240 40h50') + t(300, 44, 'q', 'start') + l('90 6v96', 'k dash') + t(40, 92, 'clk_a') + t(180, 92, 'clk_b') + t(180, 114, 'FF1 may be metastable; FF2 is safe', 'middle', 'g')],
    asyncfifo: [170, () => b(110, 14, 100, 56, 'dual-port\nmemory', 'F') + b(6, 14, 72, 56, 'write\npointer') + b(242, 14, 72, 56, 'read\npointer') + a('78 42h30') + a('242 42h-30') + b(110, 92, 100, 26, 'sync x2') + b(110, 134, 100, 26, 'sync x2') + a('30 70v35h78', 'k') + a('210 105h50v-33', 'k') + a('290 70v77h-78', 'k') + a('110 147h-50v-75', 'k') + t(84, 98, 'Gray', 'middle', 'g') + t(236, 142, 'Gray', 'middle', 'g')],
    floorplan: [180, () => b(60, 6, 200, 168, '', 'o') + [0, 1, 2, 3, 4, 5].map(i => b(76 + i * 32, 9, 14, 9, '', 'F') + b(76 + i * 32, 162, 14, 9, '', 'F')).join('') + b(76, 26, 168, 128, '', 'f') + b(82, 32, 56, 44, 'SRAM', 'F') + b(82, 84, 56, 44, 'SRAM', 'F') + b(196, 32, 42, 60, 'PLL', 'F') + t(182, 126, 'logic rows') + t(54, 92, 'die', 'end', 'g') + t(268, 92, 'pads', 'start', 'g')],
    powergrid: [170, () => b(70, 10, 180, 150, '', 'o') + `<rect x="78" y="18" width="164" height="134" class="k thick"/>` + [118, 160, 202].map(x => l(`${x} 18v134`, 'k')).join('') + [40, 58, 76, 94, 112, 130].map(y => l(`78 ${y}h164`)).join('') + t(62, 24, 'ring', 'end') + t(62, 80, 'rails', 'end') + l('64 76h12') + t(258, 71, 'stripes', 'start') + l('202 67h50') ],
    congestion: [150, () => { const v = [[2, 3, 4, 3, 2, 1], [3, 5, 8, 7, 3, 2], [2, 6, 10, 9, 4, 2], [1, 3, 5, 4, 3, 1]]; return v.map((r, j) => r.map((q, i) => `<rect x="${62 + i * 33}" y="${8 + j * 30}" width="31" height="28" rx="2" class="heat" style="opacity:${.12 + q * .088}"/>`).join('')).join('') + t(160, 146, 'dark = more wires than tracks', 'middle', 'g'); }],
    cts: [160, () => b(140, 6, 40, 24, 'root', 'F') + l('160 30v10H60v10') + l('160 40v10') + l('160 40h100v10') + [60, 160, 260].map(x => b(x - 20, 50, 40, 24, 'buf') + l(`${x} 74v10h-34v10`) + l(`${x} 84v10`) + l(`${x} 84h34v10`) + [-34, 0, 34].map(o => b(x + o - 13, 94, 26, 24, 'FF', 'f2')).join('')).join('') + t(160, 142, 'every flop, the same delay', 'middle', 'g')],
    layers: [160, () => [['M1', 'thin, cells', 8], ['M2', '', 8], ['M4', 'signals', 12], ['M8', 'long wires', 18], ['M9', 'power, clock', 24]].reduce((o, r, i) => { const y = o.y - r[2]; o.s += (i % 2 ? [0, 1, 2, 3, 4, 5].map(k => `<rect x="${64 + k * 26}" y="${y}" width="14" height="${r[2]}" class="F"/>`).join('') : `<rect x="60" y="${y}" width="150" height="${r[2]}" class="f"/>`) + t(52, y + r[2] / 2 + 5, r[0], 'end') + t(222, y + r[2] / 2 + 5, r[1], 'start', 'g'); o.y = y - 13; return o; }, { y: 150, s: '' }).s],
    antenna: [150, () => b(30, 8, 280, 17, 'long M1 collects charge') + l('48 25v10', 'k') + b(20, 35, 56, 20, 'gate', 'F') + t(88, 50, 'bad: all of it reaches the gate', 'start', 'g')
      + b(38, 76, 62, 13, '', 'f2') + t(108, 87, 'fix: jump on M2', 'start', 'g') + b(38, 98, 22, 17, '') + b(80, 98, 230, 17, 'long M1') + l('49 89v9', 'k') + l('90 89v9', 'k') + l('49 115v10', 'k') + b(20, 125, 56, 20, 'gate', 'F')],
    scan: [140, () => [20, 120, 220].map((x, i) => b(x, 40, 22, 46, '', 'f2') + ff(x + 34, 40) + l(`${x + 22} 63h12`) + a(`${x + 6} 18v20`) + t(x + 12, 14, 'logic', 'middle', 'g')).join('') + a('2 76h16', 'k') + a('94 60h10v16h14', 'k') + a('194 60h10v16h14', 'k') + a('294 60h22', 'k') + t(4, 104, 'scan in', 'start') + t(316, 104, 'scan out', 'end') + t(160, 128, 'scan enable = 1: one long shift register', 'middle', 'g')],
    sram: [160, () => l('30 14H290', 'k') + t(294, 18, 'WL', 'start') + l('40 24v116') + l('280 24v116') + t(40, 154, 'BL') + t(280, 154, 'BLB') + b(118, 56, 84, 24, 'inverter') + b(118, 96, 84, 24, 'inverter') + l('100 88v-20h18') + l('100 88v20h18') + l('202 68h18v40h-18') + b(56, 76, 28, 24, 'N', 'F') + b(236, 76, 28, 24, 'N', 'F') + l('40 88h16') + l('84 88h16') + l('220 88h16') + l('264 88h16') + l('70 14v62', 'k') + l('250 14v62', 'k')],
    latchup: [168, () => t(160, 16, 'VDD') + l('110 22h100') + b(90, 36, 52, 34, 'PNP', 'F') + b(180, 72, 52, 34, 'NPN', 'F') + l('116 22v14') + l('206 22v50') + l('116 70v52') + l('206 106v16') + l('110 122h100') + t(160, 138, 'GND') + a('142 53h64', 'k') + a('116 89h62', 'k') + t(160, 160, 'each one switches the other on', 'middle', 'g')],
    finfet: [150, () => ['Planar', 'FinFET', 'GAA'].map((s, i) => t(56 + i * 104, 140, s)).join('') + b(12, 80, 88, 36, 'channel', 'f') + b(32, 62, 48, 16, '', 'F') + b(116, 96, 88, 20, '', 'f') + b(134, 44, 52, 50, '', 'F') + b(151, 54, 18, 44, '', 'f') + b(220, 96, 88, 20, '', 'f') + b(234, 22, 60, 72, '', 'F') + [30, 52, 74].map(y => b(243, y, 42, 11, '', 'f')).join('') + t(56, 54, 'gate', 'middle', 'g') + t(160, 36, '3 sides', 'middle', 'g') + t(264, 14, 'all sides', 'middle', 'g')],
    cpu: [90, () => ['Fetch', 'Decode', 'Exec', 'Mem', 'Write'].map((s, i) => b(4 + i * 63, 18, 58, 34, s, i === 2 ? 'F' : 'f')).join('') + a('182 52v20h-46v-18', 'k') + t(192, 78, 'forwarding', 'start', 'g')]
  };
  // Work out latch and flop outputs from the same clk and D as drawn, so the picture is always right.
  function sim(mode) {
    const c = '00110011001100', q = '01110001100111'; let o = '', v = '0';
    for (let i = 0; i < c.length; i++) {
      if (mode === 0 && c[i] === '1') v = q[i];
      if (mode === 1 && c[i] === '1' && c[i - 1] === '0') v = q[i - 1];
      o += v;
    }
    return o;
  }
  return name => {
    const g = D[name]; if (!g) return '';
    return `<svg class="dia" viewBox="0 0 320 ${g[0]}" role="img" aria-label="Diagram: ${name}"><defs>${['ah', 'ak'].map(i => `<marker id="${i}" viewBox="0 0 8 8" refX="7" refY="4" markerWidth="11" markerHeight="11" markerUnits="userSpaceOnUse" orient="auto"><path d="M0 0L8 4L0 8z" class="head ${i}"/></marker>`).join('')}</defs>${g[1]()}</svg>`;
  };
})();
