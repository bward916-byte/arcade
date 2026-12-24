// JS -> Swift for the game's own code style. Numbers are Double, colours are numbers, objects are Ent.
const acorn = require('acorn'), fs = require('fs'), path = require('path');
const CFG = require('./cfg.js');
const KW = new Set('in is as let var func default repeat where guard defer internal public private self Self init subscript operator protocol extension struct class enum case switch fallthrough super nil throw throws try catch import inout static typealias rethrows Any Type do for while if else return break continue true false'.split(' '));
const id = n => (CFG.RENAME[n] || (KW.has(n) ? '`' + n + '`' : n));
const prop = n => (CFG.PROPRENAME[n] || (KW.has(n) ? '`' + n + '`' : n));
const SW = { CM: 'CvMap', N: 'Double', S: 'String', B: 'Bool', R: 'Ent', X: 'Ctx', V: 'Cv', Gr: 'Grad', M: 'NumMap', F: '(() -> Void)', void: 'Void', A: 'Any' };
const CLASSF = {};
const sw = t => !t ? 'Double' : CFG.TYPES[t] ? CFG.TYPES[t].sw : t.startsWith('C:') ? t.slice(2) : t[0] === '[' ? '[' + sw(t.slice(1, -1)) + ']' : (SW[t] || t);
const FIELD = Object.assign({}, CFG.FIELD), FNRET = Object.assign({}, CFG.FNRET), FNPAR = {}, GLOB = Object.assign({}, CFG.GLOB), FIELDSEEN = new Set(), VOTES = {};
const CTXP = new Set('fillStyle strokeStyle lineWidth globalAlpha globalCompositeOperation lineCap lineJoin font textAlign textBaseline beginPath moveTo lineTo quadraticCurveTo bezierCurveTo arc ellipse rect closePath fill stroke clip fillRect strokeRect clearRect save restore translate scale rotate setTransform drawImage fillText strokeText measureText createLinearGradient createRadialGradient getImageData setLineDash shadowBlur shadowColor canvas imageSmoothingEnabled arcTo lineDashOffset'.split(' '));
const STRONG = new Set('fillStyle strokeStyle beginPath fillRect moveTo lineTo save restore globalAlpha drawImage fillText setTransform lineWidth createLinearGradient createRadialGradient closePath'.split(' '));
const ARRP = new Set('push filter map some find forEach splice shift pop slice sort indexOf includes join concat reverse every unshift findIndex'.split(' '));
const STRP = new Set('startsWith endsWith toLowerCase toUpperCase charAt split padStart charCodeAt'.split(' '));
const MATH = { PI: 'Double.pi', sin: 'sin', cos: 'cos', tan: 'tan', abs: 'abs', min: 'min', max: 'max', floor: 'floor', ceil: 'ceil', round: 'jround', sqrt: 'sqrt', pow: 'pow', atan2: 'atan2', sign: 'sgn', hypot: 'hypot', random: 'rnd01', exp: 'exp', log: 'log', trunc: 'trunc', atan: 'atan', asin: 'asin', acos: 'acos', log2: 'log2', cbrt: 'cbrt' };
const DYNC = n => { let x = n; const last = x.right; while (x.type === 'BinaryExpression' && x.operator === '+') x = x.left; return x.type === 'Literal' && typeof x.value === 'string' && /^rgba?\(/.test(x.value) && !/\)$/.test(x.value) && last && last.type === 'Literal' && /\)$/.test(String(last.value)); };
const CALLMIN = {}; let ARGT = {}, ARGP = {};
function seen(name, args) { if (process.env.DBGS === name) args.forEach((x, i) => { if (ty(x) === 'S') console.log('ARG S', name, i, FILE, x.loc.start.line, x.type, x.operator || x.name || ''); }); if (!(name in CALLMIN) || args.length < CALLMIN[name]) CALLMIN[name] = args.length; const a = ARGT[name] = ARGT[name] || []; args.forEach((x, i) => { if (x.type === 'Identifier' || x.type === 'BinaryExpression' || x.type === 'ConditionalExpression' || x.type === 'LogicalExpression') return; const t = ty(x); if (t !== 'N' && t !== 'null' && t !== 'void' && t !== '[?]' && t !== 'F') (a[i] = a[i] || {})[t] = 1; }); }
let ENV = [], CURFN = null, WARN = [], FILE = '';
const warn = (n, m) => { WARN.push(FILE + ':' + (n && n.loc ? n.loc.start.line : '?') + ' ' + m); return '/*TODO ' + m + '*/'; };
const look = n => { for (let i = ENV.length - 1; i >= 0; i--) if (n in ENV[i]) return ENV[i][n]; return GLOB[n]; };
const LOCS = [];
const decl = (n, t) => { ENV[ENV.length - 1][n] = t; if (LOCS.length) LOCS[LOCS.length - 1][n] = t; };
function color(s) {
  let m; s = s.trim();
  const enc = (r, g, b, a) => String((Math.round(Math.max(0, Math.min(1, a)) * 4095) * 16777216 + (r << 16 | g << 8 | b))) + '.0';
  if ((m = /^#([0-9a-f]{6})$/i.exec(s))) { const v = parseInt(m[1], 16); return enc(v >> 16, v >> 8 & 255, v & 255, 1); }
  if ((m = /^#([0-9a-f])([0-9a-f])([0-9a-f])$/i.exec(s))) return enc(parseInt(m[1] + m[1], 16), parseInt(m[2] + m[2], 16), parseInt(m[3] + m[3], 16), 1);
  if ((m = /^rgba?\(([^)]*)\)$/.exec(s))) { const p = m[1].split(',').map(Number); if (p.length >= 3 && p.every(v => !isNaN(v))) return enc(p[0] | 0, p[1] | 0, p[2] | 0, p.length > 3 ? p[3] : 1); }
  if (s === 'white') return enc(255, 255, 255, 1); if (s === 'black') return enc(0, 0, 0, 1); if (s === 'transparent') return '0.0';
  return null;
}
function dynColor(n) {
  const items = []; { let x = n; while (x.type === 'BinaryExpression' && x.operator === '+') { items.unshift(x.right); x = x.left; } items.unshift(x); }
  if (!(items[0].type === 'Literal' && typeof items[0].value === 'string' && /^rgba?\(/.test(items[0].value))) return null;
  let tpl = ''; const ex = []; for (const it of items) { if (it.type === 'Literal' && typeof it.value === 'string') tpl += it.value; else { tpl += '\u0001' + ex.length + '\u0002'; ex.push(it); } }
  const m = /^rgba?\((.*)\)$/.exec(tpl); if (!m) return null; const parts = m[1].split(','); if (parts.length < 3) return null;
  const out = parts.map(p => { p = p.trim(); const q = /^\u0001(\d+)\u0002$/.exec(p); if (q) return E(ex[+q[1]]); if (!isNaN(Number(p)) && p !== '') return num(Number(p)); return null; });
  if (out.some(o => o === null)) return null; if (out.length === 3) out.push('1.0');
  return 'RGBA(' + out.join(', ') + ')';
}
const isCol = n => n && n.type === 'Literal' && typeof n.value === 'string' && color(n.value) !== null;
const elemT = t => t && t[0] === '[' ? t.slice(1, -1) : 'N';
function ty(n) {
  if (!n) return 'void';
  switch (n.type) {
    case 'Literal': return typeof n.value === 'number' ? 'N' : typeof n.value === 'string' ? (isCol(n) ? 'N' : 'S') : typeof n.value === 'boolean' ? 'B' : 'null';
    case 'TemplateLiteral': return 'S';
    case 'Identifier': if (n.name === 'undefined') return 'null'; if (n.name === 'TAU') return 'N'; return look(n.name) || 'N';
    case 'ThisExpression': return 'R';
    case 'MemberExpression': {
      if (n.object.type === 'Identifier' && n.object.name === 'Math') return 'N';
      const ot = ty(n.object);
      if (n.computed) { if (ot.startsWith('C:')) return 'F'; if (ot[0] === '[') return elemT(ot); if (ot === 'M') return 'N'; if (ot === 'CM') return 'V'; if (ot === 'S') return 'S'; if (ot === 'BY') return 'N'; if (n.object.type === 'ObjectExpression') return ty(n.object.properties[0].value); if (ot === 'R') return (CFG.KEYRET[n.object.property ? n.object.property.name : n.object.name] || 'R'); return 'N'; }
      const p = n.property.name;
      if (p === 'length') return 'N';
      if (ot.startsWith('C:')) return (CLASSF[ot.slice(2)] || {})[p] || 'N';
      if (ot === 'X' && p === 'canvas') return 'V';
      if (ot === 'ID' && p === 'data') return 'BY'; if (ot === 'V' || ot === 'X' || ot === 'Gr' || ot === 'TM' || ot === 'ID') return 'N';
      return FIELD[p] || 'N';
    }
    case 'CallExpression': {
      const c = n.callee;
      if (c.type === 'Identifier' && c.name === 'pick' && n.arguments[0]) return elemT(ty(n.arguments[0]));
      if (c.type === 'Identifier') { if (CFG.TYPES[look(c.name)]) return 'void'; if (FNRET[c.name]) return FNRET[c.name]; const lt = look(c.name); if (lt && lt.startsWith('F:')) return lt.slice(2); return 'N'; }
      if (c.type === 'MemberExpression' && !c.computed) {
        const p = c.property.name, ot = (c.object.type === 'Identifier' && c.object.name === 'Math') ? 'Math' : ty(c.object);
        if (ot === 'Math') return 'N';
        if (ot.startsWith('C:')) return FNRET[ot.slice(2) + '.' + p] || 'void';
        if (c.object.type === 'Identifier' && c.object.name === 'Object') return p === 'keys' ? '[S]' : 'R';
        if (ot[0] === '[') { if (p === 'filter' || p === 'slice' || p === 'concat' || p === 'sort' || p === 'reverse') return ot; if (p === 'map') { const f = n.arguments[0]; if (f && (f.type === 'ArrowFunctionExpression')) { ENV.push({}); f.params.forEach(q => q.type === 'Identifier' && decl(q.name, elemT(ot))); const r = f.body.type === 'BlockStatement' ? 'N' : ty(f.body); ENV.pop(); return '[' + r + ']'; } return '[N]'; } if (p === 'find' || p === 'pop' || p === 'shift') return elemT(ot); if (p === 'some' || p === 'includes' || p === 'every') return 'B'; if (p === 'join') return 'S'; if (p === 'forEach' || p === 'push' || p === 'splice') return 'void'; return 'N'; }
        if (ot === 'S') { if (p === 'startsWith' || p === 'endsWith' || p === 'includes') return 'B'; if (p === 'split') return '[S]'; if (p === 'indexOf' || p === 'charCodeAt') return 'N'; return 'S'; }
        if (ot === 'X') { if (p === 'createLinearGradient' || p === 'createRadialGradient') return 'Gr'; if (p === 'measureText') return 'TM'; if (p === 'getImageData') return 'ID'; return 'void'; }
        if (ot === 'V') return p === 'getContext' ? 'X' : 'N';
        if (p === 'toFixed') return 'S';
        if (FNRET['.' + p]) return FNRET['.' + p];
        return 'void';
      }
      if (c.type === 'MemberExpression' && c.computed && ty(c.object).startsWith('C:')) return FNRET[ty(c.object).slice(2) + '.call'] || 'void';
      return 'N';
    }
    case 'BinaryExpression': if (['==', '===', '!=', '!==', '<', '>', '<=', '>=', 'in', 'instanceof'].includes(n.operator)) return 'B'; if (n.operator === '+' && DYNC(n)) return 'N'; if (n.operator === '+' && (ty(n.left) === 'S' || ty(n.right) === 'S')) return 'S'; return 'N';
    case 'LogicalExpression': { const l = ty(n.left), r = ty(n.right); if (l === 'B' && r === 'B') return 'B'; if ((l === 'B' || r === 'B') && l !== 'null' && !(n.operator === '&&' && l === 'B')) return 'B'; if (n.operator === '&&') return r === 'null' ? l : r; return l === 'null' || l === 'N' && r !== 'N' && r !== 'null' && r !== 'B' ? r : l; }
    case 'UnaryExpression': return n.operator === '!' ? 'B' : n.operator === 'typeof' ? 'S' : 'N';
    case 'UpdateExpression': return 'N';
    case 'ConditionalExpression': { const a = ty(n.consequent); return a === 'null' ? ty(n.alternate) : a; }
    case 'AssignmentExpression': return ty(n.right);
    case 'SequenceExpression': return ty(n.expressions[n.expressions.length - 1]);
    case 'ArrayExpression': { if (!n.elements.length) return '[?]'; let t = ty(n.elements[0]); if (t === 'null' && n.elements[1]) t = ty(n.elements[1]); return '[' + t + ']'; }
    case 'ObjectExpression': return 'R';
    case 'ArrowFunctionExpression': case 'FunctionExpression': return 'F';
    case 'NewExpression': return CFG.NEW[n.callee.name] || 'R';
  }
  return 'N';
}
// walk helper that does not enter nested functions
function scan(n, f, top = true) {
  if (!n || typeof n.type !== 'string') return;
  if (!top && /Function/.test(n.type)) { return; }
  f(n);
  for (const k in n) { const v = n[k]; if (k === 'loc') continue; if (Array.isArray(v)) v.forEach(x => x && typeof x.type === 'string' && scan(x, f, false)); else if (v && typeof v.type === 'string') scan(v, f, false); }
}
function scanAll(n, f) { if (!n || typeof n.type !== 'string') return; f(n); for (const k in n) { const v = n[k]; if (k === 'loc') continue; if (Array.isArray(v)) v.forEach(x => x && typeof x.type === 'string' && scanAll(x, f)); else if (v && typeof v.type === 'string') scanAll(v, f); } }
function inferVar(name, body, dflt) {
  let t = null, votes = {};
  const vote = v => { if (v && v !== 'null' && v !== '[?]') votes[v] = (votes[v] || 0) + 1; };
  scanAll(body, n => {
    if (n.type === 'MemberExpression' && n.object.type === 'Identifier' && n.object.name === name) {
      if (n.computed) { vote(ty(n.property) === 'S' ? 'R' : '[N]'); return; }
      const p = n.property.name;
      if (p === 'getContext' || p === 'width' || p === 'height') vote('V'); else if (p === 'addColorStop') vote('Gr'); else if (STRONG.has(p)) vote('X'); else if (CTXP.has(p)) vote('xw'); else if (ARRP.has(p) && p !== 'includes' && p !== 'slice' && p !== 'indexOf') vote('[?]a'); else if (STRP.has(p)) vote('S'); else if (p === 'length' || p === 'includes' || p === 'slice' || p === 'indexOf') vote('len'); else vote('R');
    }
    if (n.type === 'BinaryExpression' && /^[!=]==?$/.test(n.operator)) { const o = n.left.type === 'Identifier' && n.left.name === name ? n.right : n.right.type === 'Identifier' && n.right.name === name ? n.left : null; if (o) { const ot = ty(o); if (ot === 'S') vote('S'); } }
    if (n.type === 'MemberExpression' && n.computed && n.property.type === 'Identifier' && n.property.name === name) { const ot = ty(n.object); if (ot === 'R' || ot === 'M' || n.object.type === 'ObjectExpression') vote('key'); }
    if (n.type === 'AssignmentExpression' && n.left.type === 'Identifier' && n.left.name === name) vote(ty(n.right));
    if (n.type === 'CallExpression' && n.callee.type === 'Identifier' && n.callee.name === name) vote('F');
    if (n.type === 'CallExpression' && n.callee.type === 'MemberExpression' && !n.callee.computed && /^(fillText|measureText|strokeText)$/.test(n.callee.property.name) && n.arguments[0] && n.arguments[0].type === 'Identifier' && n.arguments[0].name === name) vote('S');
    if (n.type === 'CallExpression' && n.callee.type === 'MemberExpression' && !n.callee.computed) { const ot = ty(n.callee.object); const fp = ot.startsWith('C:') && FNPAR[ot.slice(2) + '.' + n.callee.property.name]; if (fp) n.arguments.forEach((a, i) => { if (a.type === 'Identifier' && a.name === name && fp[i] && fp[i] !== 'N') vote(fp[i]); }); }
    if (n.type === 'CallExpression' && n.callee.type === 'Identifier' && FNPAR[n.callee.name]) n.arguments.forEach((a, i) => { if (a.type === 'Identifier' && a.name === name) { const pt = FNPAR[n.callee.name][i]; if (pt && pt !== 'N') vote(pt); } });
  });
  for (const k of ['V', 'X', 'Gr', 'F', 'S', 'R', 'B', 'M']) if (votes[k]) return k;
  for (const k in votes) if (k[0] === '[' && k !== '[?]a') return k;
  if (votes['[?]a']) return '[R]';
  if (votes.len) return 'S';
  if (votes.key && !/^(col|c|x|y|i|l|lvl|n)$/.test(name)) return 'S';
  return dflt;
}
function paramTypes(fnName, fn) {
  const ov = CFG.PARAMS[fnName] || {}; const key = CURCLS ? CURCLS + '.' + fnName : fnName;
  return fn.params.map((p, pi) => {
    const at = ARGP[key] && ARGP[key][pi] ? Object.keys(ARGP[key][pi]) : [];
    let name, def = null; if (p.type === 'AssignmentPattern') { name = p.left.name; def = p.right; } else if (p.type === 'Identifier') name = p.name; else return 'A';
    if (ov[name]) return ov[name];
    if (def) { const dt = ty(def); if (dt === 'S' || dt === 'B' || dt === 'R') return dt; if (dt[0] === '[' && dt !== '[?]') return dt; if (dt === 'N') { const u = inferVar(name, fn.body, 'N'); return u === 'S' || u === 'R' ? 'N' : u; } if (dt === 'null' || dt === '[?]') { const u = inferVar(name, fn.body, 'N'); if (u !== 'N') return u; if (at.length === 1) return at[0]; } }
    if (CFG.PFORCE[name]) return CFG.PFORCE[name];
    const iv = inferVar(name, fn.body, 'N'); if (process.env.DBGP === fnName) console.log('PARAM', fnName, name, iv, at);
    if (iv === 'N' && at.length === 1) return at[0];
    return iv;
  });
}
const pname = p => p.type === 'AssignmentPattern' ? p.left.name : p.name;
function retType(fnName, fn) {
  if (CFG.FNRET[fnName]) return CFG.FNRET[fnName];
  if (fn.body.type !== 'BlockStatement') return ty(fn.body) === 'null' ? 'R' : ty(fn.body);
  let t = 'void';
  scan(fn.body, n => { if (n.type === 'ReturnStatement' && n.argument) { const r = ty(n.argument); if (r !== 'null' && (t === 'void' || t === 'N' || t === '[?]')) t = r; else if (t === 'void') t = 'R'; } });
  return t === '[?]' ? '[R]' : t;
}
function num(v) { if (Number.isInteger(v)) return v + '.0'; let s = String(v); if (s.startsWith('.')) s = '0' + s; if (/e/.test(s) && !/\./.test(s)) s = s.replace('e', '.0e'); return s; }
function str(s) { return '"' + s.replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/\n/g, '\\n') + '"'; }
function nul(t) { if (CFG.TYPES[t]) return 'nil'; if (t === 'CM') return 'CvMap()'; return t === 'S' ? '""' : t === 'N' ? '0.0' : t === 'B' ? 'false' : t && t[0] === '[' ? '[]' : t === 'F' ? 'NOFN' : t === 'M' ? 'NumMap()' : t === 'V' ? 'NOCV' : t === 'X' ? 'NOCTX' : 'NIL'; }
function truthy(n) {
  if (n.type === 'UnaryExpression' && n.operator === '!' && n.argument.type === 'UnaryExpression' && n.argument.operator === '!') return truthy(n.argument.argument);
  if (n.type === 'UnaryExpression' && n.operator === '!') return '!' + truthy(n.argument);
  if (n.type === 'LogicalExpression') return '(' + truthy(n.left) + ' ' + n.operator + ' ' + truthy(n.right) + ')';
  const t = ty(n), e = E(n);
  if (t === 'B') return n.type === 'BinaryExpression' || n.type === 'AssignmentExpression' || n.type === 'ConditionalExpression' ? '(' + e + ')' : e;
  if (t === 'N') return '(' + e + ' != 0.0)';
  if (t === 'S') return '(' + e + ' != "")';
  if (t === 'R') return '(' + e + ' !== NIL)';
  if (t === 'V') return '(' + e + ' !== NOCV)';
  if (CFG.TYPES[t]) return '(' + e + ' != nil)';
  if (t === 'null') return 'false';
  if (t === 'F' && n.type === 'MemberExpression' && n.computed) return E(n.object) + '.has(' + E(n.property) + ')';
  if (t[0] === '[') return 'true';
  if (t === 'void') return '(' + e + ' != 0.0)';
  return '(' + e + ' != nil)' + warn(n, 'truthy ' + t);
}
function E(n, want) {
  switch (n.type) {
    case 'Literal': if (typeof n.value === 'number') return num(n.value); if (typeof n.value === 'string') { const c = color(n.value); return c !== null && want !== 'S' ? c : str(n.value); } if (n.value === null) return nul(want); return String(n.value);
    case 'TemplateLiteral': { let s = ''; n.quasis.forEach((q, i) => { s += q.value.cooked.replace(/\\/g, '\\\\').replace(/"/g, '\\"'); if (n.expressions[i]) s += '\\(' + (ty(n.expressions[i]) === 'N' ? 'str(' + E(n.expressions[i]) + ')' : E(n.expressions[i])) + ')'; }); return '"' + s + '"'; }
    case 'Identifier': if (n.name === 'undefined') return nul(want); if (n.name === 'Infinity') return 'Double.infinity'; return id(n.name);
    case 'ThisExpression': return '$0';
    case 'MemberExpression': {
      if (n.object.type === 'Identifier' && n.object.name === 'Math') return MATH[n.property.name] || warn(n, 'Math.' + n.property.name);
      if (n.computed) {
        if (n.object.type === 'ObjectExpression') { const vt = ty(n.object.properties[0].value); return '([' + n.object.properties.map(p => str(p.key.name || String(p.key.value)) + ': ' + E(p.value)).join(', ') + '][' + (ty(n.property) === 'N' ? 'str(' + E(n.property) + ')' : E(n.property)) + '] ?? ' + nul(vt) + ')'; }
        const kt = ty(n.object); if ((kt === 'R' || kt === 'M' || kt === 'CM') && ty(n.property) === 'N') return E(n.object) + '[str(' + E(n.property) + ')]';
        return E(n.object) + '[' + E(n.property) + ']';
      }
      const p = n.property.name; if (ty(n.object) === 'R') FIELDSEEN.add(p);
      return E(n.object) + '.' + prop(p);
    }
    case 'CallExpression': return call(n);
    case 'BinaryExpression': {
      let op = n.operator; const lt = ty(n.left), rt = ty(n.right);
      if (op === '===' || op === '!==' || op === '==' || op === '!=') {
        const ref = t => t === 'R' || t === 'V' || t === 'X';
        const o2 = (ref(lt) || ref(rt)) ? (op[0] === '!' ? '!==' : '===') : (op[0] === '!' ? '!=' : '==');
        return P(n.left, n, rt) + ' ' + o2 + ' ' + P(n.right, n, lt);
      }
      if (op === '|' && n.right.type === 'Literal' && n.right.value === 0) return 'trunc(' + E(n.left) + ')';
      if (op === '>>' || op === '&' || op === '|' || op === '^' || op === '<<' || op === '>>>') return 'bitop(' + E(n.left) + ', ' + str(op) + ', ' + E(n.right) + ')';
      if (op === '**') return 'pow(' + E(n.left) + ', ' + E(n.right) + ')';
      if (op === 'in') return E(n.right) + '.has(' + E(n.left) + ')';
      if (op === '+' && DYNC(n)) { const dc = dynColor(n); if (dc) return dc; }
      if (op === '+' && (lt === 'S' || rt === 'S')) { const f = (x, t) => t === 'N' ? 'str(' + E(x) + ')' : P(x, n); return f(n.left, lt) + ' + ' + f(n.right, rt); }
      if (['+', '-', '*', '/'].includes(op) && (lt === 'B' || rt === 'B')) { const f = (x, t) => t === 'B' ? '(' + E(x) + ' ? 1.0 : 0.0)' : P(x, n); return f(n.left, lt) + ' ' + op + ' ' + f(n.right, rt); }
      return P(n.left, n) + ' ' + op + ' ' + P(n.right, n, null, true);
    }
    case 'LogicalExpression': {
      const lt = ty(n.left), rt = ty(n.right);
      if (lt === 'B' && rt === 'B') return P(n.left, n) + ' ' + n.operator + ' ' + P(n.right, n);
      if ((lt === 'B' || rt === 'B') && lt !== 'null' && !(n.operator === '&&' && lt === 'B')) return '(' + truthy(n.left) + ' ' + n.operator + ' ' + truthy(n.right) + ')';
      if (n.operator === '||') { if (lt === 'null') return E(n.right, want); return 'or(' + E(n.left, rt) + ', ' + E(n.right, lt) + ')'; }
      if (n.operator === '&&') { if (rt === 'B') return '(' + truthy(n.left) + ' && ' + E(n.right) + ')'; return '(' + truthy(n.left) + ' ? ' + E(n.right) + ' : ' + nul(rt) + ')'; }
      return E(n.left) + ' ?? ' + E(n.right);
    }
    case 'UnaryExpression': if (n.operator === '!') return truthy(n); if (n.operator === '-' || n.operator === '+') return (n.operator === '-' ? '-' : '') + P(n.argument, n); if (n.operator === '~' && n.argument.type === 'UnaryExpression' && n.argument.operator === '~') return 'trunc(' + E(n.argument.argument) + ')'; if (n.operator === 'void') return nul(want); return warn(n, 'unary ' + n.operator);
    case 'UpdateExpression': return (n.prefix ? 'preInc' : 'postInc') + '(&' + E(n.argument) + ', ' + (n.operator === '++' ? '1.0' : '-1.0') + ')';
    case 'ConditionalExpression': { const a = ty(n.consequent), b = ty(n.alternate), w = a === 'null' ? (b === 'null' ? want : b) : a; return '(' + truthy(n.test) + ' ? ' + E(n.consequent, w) + ' : ' + E(n.alternate, w) + ')'; }
    case 'AssignmentExpression': return '(' + assign(n) + ')' + warn(n, 'assign-expr');
    case 'SequenceExpression': return '(' + E(n.expressions[n.expressions.length - 1]) + ')';
    case 'ArrayExpression': { const et = want && want[0] === '[' ? want.slice(1, -1) : null; return '[' + n.elements.map(e => e.type === 'SpreadElement' ? warn(n, 'spread') : E(e, et)).join(', ') + ']'; }
    case 'ObjectExpression': return obj(n, want);
    case 'ArrowFunctionExpression': case 'FunctionExpression': return closure(n);
    case 'NewExpression': return (CFG.NEWMAP[n.callee.name] || n.callee.name) + '(' + n.arguments.map(a => E(a)).join(', ') + ')';
    case 'SpreadElement': return warn(n, 'spread');
  }
  return warn(n, 'expr ' + n.type);
}
const PREC = { '||': 1, '&&': 2, '==': 4, '!=': 4, '===': 4, '!==': 4, '<': 5, '>': 5, '<=': 5, '>=': 5, '+': 7, '-': 7, '*': 8, '/': 8, '%': 8 };
function P(n, parent, want, right) {
  const e = E(n, want);
  if (n.type === 'BinaryExpression' || n.type === 'LogicalExpression') {
    const selfDelim = n.type === 'BinaryExpression' ? (['|', '&', '^', '>>', '<<', '>>>', '**', 'in'].includes(n.operator) || (n.operator === '+' && DYNC(n))) : !(ty(n.left) === 'B' && ty(n.right) === 'B');
    if (selfDelim) return e;
    const a = PREC[n.operator] || 0, b = PREC[parent.operator] || 9;
    if (parent.type === 'UnaryExpression' || a < b || (a === b && right) || (a >= 4 && a <= 5)) return '(' + e + ')';
    return e;
  }
  if (n.type === 'UnaryExpression' && n.operator === '-' && parent.type !== 'UnaryExpression') return right ? '(' + e + ')' : e;
  if (n.type === 'UnaryExpression' && parent.type === 'UnaryExpression') return '(' + e + ')';
  return e;
}
function stmtLike(n) { return n.type === 'AssignmentExpression' || n.type === 'UpdateExpression' || n.type === 'SequenceExpression' || (n.type === 'ConditionalExpression' && (stmtLike(n.consequent) || stmtLike(n.alternate) || ty(n.consequent) === 'void')) || (n.type === 'LogicalExpression' && (stmtLike(n.right) || ty(n.right) === 'void')); }
function closure(n, forceTypes, wantB, padTo) {
  ENV.push({});
  const names = n.params.map(pname); const pads = []; while (padTo && names.length + pads.length < padTo) pads.push('_');
  const types = forceTypes || n.params.map(() => null);
  names.forEach((nm, i) => decl(nm, types[i] || CFG.PNAME[nm] && (CFG.CLOSUREP[nm] || 'N') || 'N'));
  let body;
  const prevF = CURFN; if (wantB) CURFN = { name: '', rt: 'B' }; else if (n.body.type === 'BlockStatement') { let r = 'void'; scan(n.body, q => { if (q.type === 'ReturnStatement' && q.argument) r = ty(q.argument); }); CURFN = { name: '', rt: r }; }
  if (n.body.type === 'BlockStatement') body = '\n' + block(n.body.body) + IND();
  else if (wantB) body = ' return ' + truthy(n.body) + ' ';
  else { const t = ty(n.body); body = (t === 'void' || stmtLike(n.body)) ? ' ' + stmtExpr(n.body).trim() + ' ' : ' return ' + E(n.body) + ' '; }
  ENV.pop(); CURFN = prevF;
  return '{ ' + (names.length + pads.length ? (names.length + pads.length === 1 ? id(names[0]) : '(' + names.map(id).concat(pads).join(', ') + ')') + ' in' : '') + body + '}';
}
function closureT(n, ets, wb) { return closure(n, ets, wb); }
function obj(n, want) {
  if (want === 'CM') return 'CvMap()';
  if (want === 'M') return n.properties.length ? 'NumMap.of([' + n.properties.map(p => '(' + str(p.key.name || String(p.key.value)) + ', ' + E(p.value) + ')').join(', ') + '])' : 'NumMap()';
  if (!n.properties.length) return 'Ent()';
  const parts = n.properties.map(p => {
    if (p.type === 'SpreadElement') return '$0.assign(' + E(p.argument) + ')';
    const k = p.key.type === 'Identifier' && !p.computed ? p.key.name : p.key.type === 'Literal' ? String(p.key.value) : null;
    if (k === null) return '$0[' + E(p.key) + '] = ' + E(p.value);
    FIELDSEEN.add(k);
    let vt = ty(p.value); const ft = FIELD[k];
    if (p.value.type === 'FunctionExpression' || p.value.type === 'ArrowFunctionExpression') { vote(k, 'F'); return '$0.' + prop(k) + ' = ' + closure(p.value, null, false, CFG.FARITY[k]); }
    vote(k, vt);
    if (!/^[A-Za-z_$][\w$]*$/.test(k)) return '$0[' + str(k) + '] = ' + E(p.value, ft);
    if ((ft || 'N') === 'N' && vt === 'B') return '$0.' + prop(k) + ' = (' + E(p.value) + ' ? 1.0 : 0.0)';
    if (ft === 'B' && vt !== 'B') return '$0.' + prop(k) + ' = ' + truthy(p.value);
    return '$0.' + prop(k) + ' = ' + E(p.value, ft || (vt === 'null' ? 'N' : vt));
  });
  return 'Ent.mk { ' + parts.join('; ') + ' }';
}
function vote(k, t) { if (!t || t === 'null' || t === 'void') return; if (process.env.DBG && process.env.DBG.split(',').includes(k)) console.log('VOTE', k, t, FILE, CURFN && CURFN.name); if (t === '[?]') t = '[?]'; (VOTES[k] = VOTES[k] || {})[t] = 1; }
function call(n) {
  const c = n.callee; let args = n.arguments;
  if (c.type === 'MemberExpression' && !c.computed) {
    const p = c.property.name, o = c.object;
    if (o.type === 'Identifier' && o.name === 'Math') return (MATH[p] || warn(n, 'Math.' + p)) + '(' + args.map(a => E(a)).join(', ') + ')';
    if (o.type === 'Identifier' && o.name === 'Object') { if (p === 'keys') return 'keys(' + E(args[0]) + ')'; if (p === 'assign') return 'assign(' + args.map(a => E(a)).join(', ') + ')'; }
    if (o.type === 'Identifier' && o.name === 'JSON') return warn(n, 'JSON');
    const ot = ty(o);
    if (ot.startsWith('C:')) seen(ot.slice(2) + '.' + p, args);
    if (ot.startsWith('C:')) { const fp = FNPAR[ot.slice(2) + '.' + p] || []; if (p === 'push') return warn(n,'push on class'); return E(o) + '.' + prop(p) + '(' + args.map((a, i) => E(a, fp[i])).join(', ') + ')'; }
    if (o.type === 'MemberExpression' && !o.computed && ty(o.object).startsWith('C:') && p === 'push' && args[0]) { const cf = CLASSF[ty(o.object).slice(2)]; const at = ty(args[0]); if (cf && at !== 'null') cf[o.property.name] = '[' + at + ']'; }
    if (ot[0] === '[') {
      const et = elemT(ot);
      const cl = (a, k = 1, wb = false) => a && /Function/.test(a.type) ? closureT(a, a.params.map((_, i) => i < k ? et : 'N'), wb) : a ? E(a) : '';
      if (p === 'push') { if (o.type === 'MemberExpression' && !o.computed && args[0]) { const at = ty(args[0]); if (at !== 'null') vote(o.property.name, '[' + at + ']'); } return E(o) + '.append(' + E(args[0], et) + ')'; }
      if (p === 'sort') return E(o) + '.jsort(' + cl(args[0], 2) + ')';
      if (p === 'forEach' || p === 'map' || p === 'filter' || p === 'some' || p === 'find' || p === 'every' || p === 'findIndex') return E(o) + '.j' + p + '(' + cl(args[0], 1, p !== 'forEach' && p !== 'map') + ')';
      if (p === 'reduce') return E(o) + '.jreduce(' + closureT(args[0], ['N', et]) + ', ' + E(args[1]) + ')';
      if (p === 'includes' || p === 'indexOf') return E(o) + '.j' + p + '(' + E(args[0], et) + ')';
      if (p === 'reverse') return E(o) + '.jreverse()';
      return E(o) + '.' + p + '(' + args.map(a => E(a)).join(', ') + ')';
    }
    if (p === 'toFixed') return 'fixed(' + E(o) + ', ' + (args[0] ? E(args[0]) : '0.0') + ')';
    if (p === 'toString') return 'str(' + E(o) + ')';
    if (ot === 'X' && /^(fillText|strokeText|measureText)$/.test(p) && args[0] && ty(args[0]) === 'N') return E(o) + '.' + p + '(' + ['str(' + E(args[0]) + ')'].concat(args.slice(1).map(a => E(a))).join(', ') + ')';
    const fp = FNPAR['.' + p] || [];
    if (ot === 'R' && CFG.TYPES[FIELD[p]]) { FIELDSEEN.add(p); return E(o) + '.' + prop(p) + '?(' + args.map(a => E(a)).join(', ') + ')'; }
    if (ot === 'R') FIELDSEEN.add(p);
    return E(o) + '.' + prop(p) + '(' + args.map((a, i) => E(a, fp[i])).join(', ') + ')';
  }
  if (c.type === 'Identifier') {
    seen(CFG.RENAME[c.name] && CURCLS ? CURCLS + '.' + CFG.RENAME[c.name] : c.name, args);
    const fp = FNPAR[c.name] || [];
    if (CFG.TYPES[look(c.name)]) return id(c.name) + '?(' + args.map(a => E(a)).join(', ') + ')';
    if (CFG.CALLMAP[c.name]) return CFG.CALLMAP[c.name] + '(' + args.map((a, i) => E(a, fp[i])).join(', ') + ')';
    return id(c.name) + '(' + args.map((a, i) => /Function/.test(a.type) && fp[i] && fp[i].startsWith('F') ? closure(a) : E(a, fp[i])).join(', ') + ')';
  }
  if (c.type === 'MemberExpression' && c.computed && ty(c.object).startsWith('C:')) return E(c.object) + '.call(' + [E(c.property)].concat(args.map(a => E(a))).join(', ') + ')';
  return E(c) + '(' + args.map(a => E(a)).join(', ') + ')';
}
function assign(n) {
  const lt = ty(n.left);
  if (CFG.TYPES[lt] && n.right.type === 'Identifier' && FNPAR[n.right.name]) { const ar = CFG.TYPES[lt].arity, k = FNPAR[n.right.name].length; const ps = []; for (let i = 0; i < ar; i++) ps.push(i < k ? 'a' + i : '_'); return E(n.left) + ' = { (' + ps.join(', ') + ') in ' + id(n.right.name) + '(' + ps.filter(p => p !== '_').join(', ') + ') }'; }
  if (CFG.TYPES[lt] && /Function/.test(n.right.type)) return E(n.left) + ' = ' + closure(n.right, null, false, CFG.TYPES[lt].arity);
  if (n.left.type === 'MemberExpression' && !n.left.computed && ty(n.left.object).startsWith('C:') && n.operator === '=') { const cf = CLASSF[ty(n.left.object).slice(2)]; const rt = ty(n.right); if (cf && rt !== 'null' && !(cf[n.left.property.name] && cf[n.left.property.name] !== '[?]')) cf[n.left.property.name] = rt; }
  if (n.left.type === 'MemberExpression' && !n.left.computed && n.operator === '=') vote(n.left.property.name, ty(n.right));
  if (n.operator === '=' && n.right.type === 'AssignmentExpression' && n.right.operator === '=') return assign(n.right) + '; ' + E(n.left) + ' = ' + E(n.right.left);
  let op = n.operator; if (op === '|=' || op === '&=' || op === '>>=' || op === '<<=') return E(n.left) + ' = bitop(' + E(n.left) + ', ' + str(op.slice(0, -1)) + ', ' + E(n.right) + ')';
  if (op === '**=') return E(n.left) + ' = pow(' + E(n.left) + ', ' + E(n.right) + ')';
  if (op === '||=') return E(n.left) + ' = or(' + E(n.left) + ', ' + E(n.right) + ')';
  if (op === '+=' && lt === 'S' && ty(n.right) === 'N') return E(n.left) + ' += str(' + E(n.right) + ')';
  if (lt === 'B' && ty(n.right) !== 'B' && op === '=') return E(n.left) + ' = ' + truthy(n.right);
  if (lt === 'N' && ty(n.right) === 'B' && op === '=') return E(n.left) + ' = (' + E(n.right) + ' ? 1.0 : 0.0)';
  if (n.right.type === 'AssignmentExpression') return warn(n, 'chain') + E(n.left) + ' ' + op + ' ' + E(n.right);
  return E(n.left) + ' ' + op + ' ' + E(n.right, lt);
}
let CURCLS = null; const PREVRET = {};
let DEPTH = 0; const IND = () => '  '.repeat(DEPTH);
function stmtExpr(e) {
  switch (e.type) {
    case 'AssignmentExpression': if (e.left.type === 'ArrayPattern') { const tn = '__a' + e.loc.start.line + '_' + e.loc.start.column; return IND() + 'let ' + tn + ' = ' + E(e.right) + '\n' + e.left.elements.map((x, i) => x ? IND() + E(x) + ' = ' + tn + '[' + i + ']\n' : '').join(''); } return IND() + assign(e) + '\n';
    case 'UpdateExpression': return IND() + E(e.argument) + (e.operator === '++' ? ' += 1.0' : ' -= 1.0') + '\n';
    case 'SequenceExpression': return e.expressions.map(stmtExpr).join('');
    case 'ConditionalExpression': return IND() + 'if ' + truthy(e.test) + ' {\n' + ind(() => stmtExpr(e.consequent)) + IND() + '} else {\n' + ind(() => stmtExpr(e.alternate)) + IND() + '}\n';
    case 'LogicalExpression': return IND() + 'if ' + (e.operator === '&&' ? truthy(e.left) : '!' + truthy(e.left)) + ' {\n' + ind(() => stmtExpr(e.right)) + IND() + '}\n';
    case 'CallExpression': { if (e.callee.type === 'MemberExpression' && !e.callee.computed && (e.callee.property.name === 'sort' || e.callee.property.name === 'reverse') && ty(e.callee.object)[0] === '[') return IND() + E(e.callee.object) + ' = ' + E(e) + '\n'; const t = ty(e); return IND() + (t !== 'void' ? '_ = ' : '') + E(e) + '\n'; }
    case 'UnaryExpression': if (e.operator === 'delete') return IND() + E(e.argument.object) + '.remove(' + (e.argument.computed ? E(e.argument.property) : str(e.argument.property.name)) + ')\n';
  }
  return IND() + '_ = ' + E(e) + '\n';
}
function ind(f) { DEPTH++; const s = f(); DEPTH--; return s; }
function block(list) { ENV.push({}); const s = ind(() => list.map(S).join('')); ENV.pop(); return s; }
function body(n) { return n.type === 'BlockStatement' ? block(n.body) : block([n]); }
function fnDecl(name, fn, nested) {
  const pt = paramTypes(name, fn); FNPAR[name] = pt;
  ENV.push({}); fn.params.forEach((p, i) => { decl(pname(p), pt[i]); if (pt[i] && pt[i][0] === '[') aliasCheck(pname(p), fn.body, fn); });
  const rkey = (CURCLS || '') + '/' + name + '/' + fn.loc.start.line + '/' + fn.loc.start.column; const rt = CFG.FNRET[name] || PREVRET[rkey] || retType(name, fn); FNRET[name] = rt === 'null' ? 'R' : rt; LOCS.push({});
  if (nested) ENV[ENV.length - 2][name] = 'F:' + FNRET[name];
  const ov = CFG.PARAMSW[name] || {};
  const ps = fn.params.map((p, i) => { const nm = pname(p); let s = '_ ' + id(nm) + ': ' + (ov[nm] || (pt[i] === 'F' ? '@escaping () -> Void' : sw(pt[i]))); if (p.type === 'AssignmentPattern') s += ' = ' + E(p.right, pt[i]); else { const key = CURCLS ? CURCLS + '.' + name : name; if (key in CALLMIN && i >= CALLMIN[key] || CFG.ALLDEF.has(name)) s += ' = ' + nul(pt[i]); } return s; });
  const muts = new Set(); scan(fn.body, n => { if (n.type === 'AssignmentExpression' && n.left.type === 'Identifier') muts.add(n.left.name); if (n.type === 'UpdateExpression' && n.argument.type === 'Identifier') muts.add(n.argument.name); });
  const prev = CURFN; CURFN = { name, rt: FNRET[name] };
  let s = IND() + 'func ' + id(name) + '(' + ps.join(', ') + ')' + (FNRET[name] !== 'void' ? ' -> ' + sw(FNRET[name]) : '') + ' {\n';
  DEPTH++; for (const p of fn.params) { const nm = pname(p); if (muts.has(nm)) s += IND() + 'var ' + id(nm) + ' = ' + id(nm) + '\n'; }
  if (fn.body.type === 'BlockStatement') { DEPTH--; s += block(fn.body.body); DEPTH++; const last = fn.body.body[fn.body.body.length - 1]; if (FNRET[name] !== 'void' && !(last && last.type === 'ReturnStatement')) s += IND() + 'return ' + nul(FNRET[name]) + '\n'; }
  else if (FNRET[name] === 'void') s += stmtExpr(fn.body); else s += IND() + 'return ' + E(fn.body, FNRET[name]) + '\n';
  DEPTH--; CURFN = prev;
  const loc = LOCS.pop(); ENV.push(loc); const r2 = retType(name, fn); ENV.pop(); PREVRET[rkey] = r2 === 'null' ? 'R' : r2;
  ENV.pop();
  return s + IND() + '}\n';
}
function varDecl(n) {
  let s = '';
  for (const d of n.declarations) {
    if (d.id.type === 'ArrayPattern') { const t = ty(d.init), et = elemT(t); s += IND() + 'let __t' + d.loc.start.line + '_' + d.loc.start.column + ' = ' + E(d.init) + '\n'; d.id.elements.forEach((e, i) => { if (e) { decl(e.name, et); s += IND() + 'var ' + id(e.name) + ' = __t' + d.loc.start.line + '_' + d.loc.start.column + '[' + i + ']\n'; } }); continue; }
    if (d.id.type === 'ObjectPattern') { const tn = '__o' + d.loc.start.line + '_' + d.loc.start.column; s += IND() + 'let ' + tn + ' = ' + E(d.init) + '\n'; for (const pr of d.id.properties) { const k = pr.key.name, v = pr.value.name; FIELDSEEN.add(k); decl(v, FIELD[k] || 'N'); s += IND() + 'var ' + id(v) + ' = ' + tn + '.' + prop(k) + '\n'; } continue; }
    const name = d.id.name; if (CFG.SKIP.has(name) && DEPTH === 0) continue;
    if (d.init && /Function/.test(d.init.type) && !(CFG.CLOSUREVAR.has(name))) { s += fnDecl(name, d.init, DEPTH > 0); continue; }
    let t = d.init ? ty(d.init) : 'null';
    const scope = CURBODY[CURBODY.length - 1];
    if (CFG.VART[name] && DEPTH === 0) t = CFG.VART[name];
    else if (CURFN && CFG.LOCALT[CURFN.name + '.' + name]) t = CFG.LOCALT[CURFN.name + '.' + name];
    else if (t === 'null' || t === '[?]' || !d.init) { const u = inferVar(name, scope, t === '[?]' ? '[?]' : 'R'); if (t === '[?]') { const g = arrGuess(name, scope, true); t = g || (u[0] === '[' && u !== '[?]' ? u : '[R]'); } else t = u; }
    decl(name, t); if (DEPTH === 0) GLOB[name] = t;
    if (t[0] === '[' && d.init && (d.init.type === 'Identifier' || d.init.type === 'MemberExpression' || d.init.type === 'ConditionalExpression' || d.init.type === 'LogicalExpression')) aliasCheck(name, scope, d);
    const needT = t === 'CM' || !d.init || d.init.type === 'ArrayExpression' || (d.init.type === 'Literal' && d.init.value === null) || t === 'M' || (d.init.type==='ObjectExpression'&&t!=='R');
    s += IND() + 'var ' + id(name) + (needT ? ': ' + sw(t) : '') + ' = ' + (d.init ? E(d.init, t) : nul(t)) + '\n';
  }
  return s;
}
function aliasCheck(name, scope, node) { let m = false; scanAll(scope, n => { if (n.type === 'CallExpression' && n.callee.type === 'MemberExpression' && n.callee.object.type === 'Identifier' && n.callee.object.name === name && /^(push|splice|pop|shift|unshift|sort|reverse)$/.test(n.callee.property.name)) m = true; if (n.type === 'AssignmentExpression' && n.left.type === 'MemberExpression' && n.left.object.type === 'Identifier' && n.left.object.name === name && (n.left.computed || n.left.property.name === 'length')) m = true; }); if (m) warn(node, 'ALIAS array ' + name + ' is changed through a copy'); }
function arrGuess(name, scope, strict) { let t = null; scanAll(scope, n => { if (!t && n.type === 'CallExpression' && n.callee.type === 'MemberExpression' && n.callee.object.type === 'Identifier' && n.callee.object.name === name && (n.callee.property.name === 'push' || n.callee.property.name === 'unshift') && n.arguments[0]) { const a = ty(n.arguments[0]); if (a !== 'null') t = '[' + a + ']'; } }); return t || (strict ? null : '[R]'); }
let CURBODY = [];
function S(n) {
  switch (n.type) {
    case 'EmptyStatement': return '';
    case 'ExpressionStatement': if (n.directive) return ''; return stmtExpr(n.expression);
    case 'VariableDeclaration': return varDecl(n);
    case 'FunctionDeclaration': if (CFG.SKIP.has(n.id.name) && DEPTH === 0) return ''; return fnDecl(n.id.name, n, DEPTH > 0);
    case 'ReturnStatement': if (n.argument && /Function/.test(n.argument.type) && CURFN && CFG.TYPES[CURFN.rt]) return IND() + 'return ' + closure(n.argument, CFG.TYPES[CURFN.rt].ptypes, false, CFG.TYPES[CURFN.rt].arity) + '\n'; if (n.argument && n.argument.type === 'AssignmentExpression') return IND() + assign(n.argument) + '\n' + IND() + 'return ' + E(n.argument.left) + '\n'; return IND() + 'return' + (n.argument ? ' ' + (CURFN && CURFN.rt === 'B' && ty(n.argument) !== 'B' ? truthy(n.argument) : E(n.argument, CURFN ? CURFN.rt : null)) : '') + '\n';
    case 'IfStatement': { let s = IND() + 'if ' + truthy(n.test) + ' {\n' + body(n.consequent) + IND() + '}'; if (n.alternate) { if (n.alternate.type === 'IfStatement') s += ' else ' + S(n.alternate).trimStart(); else s += ' else {\n' + body(n.alternate) + IND() + '}\n'; } else s += '\n'; return s; }
    case 'BlockStatement': return IND() + 'do {\n' + block(n.body) + IND() + '}\n';
    case 'ForStatement': {
      const i = n.init, t = n.test, u = n.update;
      if (i && i.type === 'VariableDeclaration' && i.declarations.length === 1 && t && t.type === 'BinaryExpression' && t.left.type === 'Identifier' && t.left.name === i.declarations[0].id.name && u && u.type === 'UpdateExpression' && u.argument.name === t.left.name) {
        const v = t.left.name; let mut = false; scanAll(n.body, q => { if ((q.type === 'AssignmentExpression' && q.left.type === 'Identifier' && q.left.name === v) || (q.type === 'UpdateExpression' && q.argument.name === v)) mut = true; });
        let dyn = false; scanAll(t.right, q => { if (q.type === 'CallExpression') dyn = true; });
        if (!mut && !dyn || !mut && t.right.type==='MemberExpression') {
          ENV.push({ [v]: 'N' }); let s;
          if (u.operator === '++' && (t.operator === '<' || t.operator === '<=')) s = IND() + 'for ' + id(v) + ' in rng(' + E(i.declarations[0].init) + ', ' + E(t.right) + (t.operator === '<=' ? ' + 1.0' : '') + ') {\n' + body(n.body) + IND() + '}\n';
          else if (u.operator === '--' && (t.operator === '>=' || t.operator === '>')) s = IND() + 'for ' + id(v) + ' in rngDown(' + E(i.declarations[0].init) + ', ' + E(t.right) + (t.operator === '>' ? ' + 1.0' : '') + ') {\n' + body(n.body) + IND() + '}\n';
          ENV.pop(); if (s) return s;
        }
      }
      ENV.push({}); let s = IND() + 'do {\n'; DEPTH++; if (i) s += i.type === 'VariableDeclaration' ? varDecl(i) : stmtExpr(i);
      let hasCont = false; scan(n.body, q => { if (q.type === 'ContinueStatement') hasCont = true; });
      s += IND() + 'while ' + (t ? truthy(t) : 'true') + ' {\n' + (hasCont ? ind(() => IND() + 'defer {\n' + ind(() => u ? stmtExpr(u) : '') + IND() + '}\n') : '') + body(n.body) + (u && !hasCont ? ind(() => stmtExpr(u)) : '') + IND() + '}\n'; DEPTH--; ENV.pop();
      return s + IND() + '}\n';
    }
    case 'ForOfStatement': {
      const at = ty(n.right), et = elemT(at), d = n.left.declarations[0].id; ENV.push({}); let s;
      if (d.type === 'ArrayPattern') { const it = elemT(et); const tn = '__e' + n.loc.start.line + '_' + n.loc.start.column; s = IND() + 'for ' + tn + ' in ' + E(n.right) + ' {\n'; DEPTH++; d.elements.forEach((e, i) => { if (e) { decl(e.name, it); s += IND() + 'let ' + id(e.name) + ' = ' + tn + '[' + i + ']\n'; } }); DEPTH--; }
      else { decl(d.name, et); s = IND() + 'for ' + id(d.name) + ' in ' + E(n.right) + ' {\n'; }
      s += body(n.body) + IND() + '}\n'; ENV.pop(); return s;
    }
    case 'ForInStatement': { const d = n.left.declarations[0].id; ENV.push({ [d.name]: 'S' }); const s = IND() + 'for ' + id(d.name) + ' in keys(' + E(n.right) + ') {\n' + body(n.body) + IND() + '}\n'; ENV.pop(); return s; }
    case 'WhileStatement': return IND() + 'while ' + truthy(n.test) + ' {\n' + body(n.body) + IND() + '}\n';
    case 'DoWhileStatement': return IND() + 'repeat {\n' + body(n.body) + IND() + '} while ' + truthy(n.test) + '\n';
    case 'BreakStatement': return IND() + 'break\n';
    case 'ContinueStatement': return IND() + 'continue\n';
    case 'TryStatement': return IND() + 'do {\n' + block(n.block.body) + IND() + '}\n';
    case 'SwitchStatement': return IND() + warn(n, 'switch') + '\n';
  }
  return IND() + warn(n, 'stmt ' + n.type) + '\n';
}
function method(cls, key, fn) {
  const sp = FNPAR[key], sr = FNRET[key];
  const s = fnDecl(key, fn, false); FNPAR[cls + '.' + key] = FNPAR[key]; FNRET[cls + '.' + key] = FNRET[key];
  if (sp === undefined) delete FNPAR[key]; else FNPAR[key] = sp; if (sr === undefined) delete FNRET[key]; else FNRET[key] = sr;
  return s;
}
function classEmit(cls, members, ctor) {
  CLASSF[cls] = CLASSF[cls] || {};
  let s = 'final class ' + cls + ' {\n'; DEPTH = 1; ENV.push({ K: 'C:' + cls }); CURCLS = cls;
  for (const p of ctor) { s += '  let ' + id(p.name) + ': ' + sw(p.t) + '\n'; decl(p.name, p.t); }
  s += '  var K: ' + cls + ' { return self }\n';
  s += '  init(' + ctor.map(p => '_ ' + id(p.name) + ': ' + sw(p.t)).join(', ') + ') {' + ctor.map(p => ' self.' + id(p.name) + ' = ' + id(p.name)).join(';') + ' }\n';
  let disp = null; const names = [];
  for (const m of members) {
    if (/Function/.test(m.value.type)) { s += method(cls, m.key, m.value); names.push(m.key); if (!disp) disp = { p: FNPAR[cls + '.' + m.key], n: m.value.params.map(pname) }; }
    else { const t0 = ty(m.value); if (!CLASSF[cls][m.key] || CLASSF[cls][m.key] === '[?]') CLASSF[cls][m.key] = CLASSF[cls][m.key] || t0; }
  }
  for (const k in CLASSF[cls]) { const t = CLASSF[cls][k] === '[?]' ? '[R]' : CLASSF[cls][k]; if (names.includes(k)) continue; s += '  var ' + prop(k) + ': ' + sw(t) + ' = ' + nul(t) + '\n'; }
  if (CFG.DISPATCH.has(cls) && disp) {
    const rts = names.map(k => FNRET[cls + '.' + k]); const rt = rts.includes('N') ? 'N' : 'void'; FNRET[cls + '.call'] = rt;
    s += '  func has(_ k: String) -> Bool { return [' + names.map(str).join(', ') + '].contains(k) }\n';
    s += '  func call(_ k: String, ' + disp.n.map((nm, i) => '_ ' + id(nm) + ': ' + sw(disp.p[i])).join(', ') + ')' + (rt === 'N' ? ' -> Double' : '') + ' {\n    switch k {\n';
    names.forEach((k, i) => { const ar = FNPAR[cls + '.' + k].length; const callS = prop(k) + '(' + disp.n.slice(0, ar).map(id).join(', ') + ')'; s += '    case ' + str(k) + ': ' + (rt === 'N' ? (rts[i] === 'N' ? 'return ' + callS : callS + '; return 0.0') : (rts[i] === 'void' ? callS : '_ = ' + callS)) + '\n'; });
    s += '    default: ' + (rt === 'N' ? 'return 0.0' : 'break') + '\n    }\n  }\n';
  }
  ENV.pop(); DEPTH = 0; CURCLS = null;
  return s + '}\n';
}
function classLit(name, objn) {
  const cls = name + '_T'; GLOB[name] = 'C:' + cls;
  return classEmit(cls, objn.properties.map(p => ({ key: p.key.name || String(p.key.value), value: p.value })), []) + 'let ' + name + ' = ' + cls + '()\n';
}
function classFn(n) {
  const cls = CFG.CLASSFN[n.id.name], members = [], alias = {};
  const pt = paramTypes(n.id.name, n); const ctor = n.params.map((p, i) => ({ name: pname(p), t: pt[i] }));
  FNPAR[n.id.name] = pt; FNRET[n.id.name] = 'C:' + cls;
  const add = (key, value) => { const i = members.findIndex(m => m.key === key); if (i >= 0) members[i].key = key + '0'; members.push({ key, value }); };
  for (const st of n.body.body) {
    if (st.type === 'VariableDeclaration') for (const d of st.declarations) {
      if (d.init && d.init.type === 'ObjectExpression') d.init.properties.forEach(p => add(p.key.name, p.value));
      else if (d.init && d.init.type === 'MemberExpression' && d.init.object.name === 'K') alias[d.id.name] = d.init.property.name + '0';
      else warn(d, 'classFn decl');
    } else if (st.type === 'ExpressionStatement' && st.expression.type === 'AssignmentExpression' && st.expression.left.type === 'MemberExpression' && st.expression.left.object.name === 'K') add(st.expression.left.property.name, st.expression.right);
    else if (st.type === 'ExpressionStatement' && st.expression.type === 'CallExpression' && st.expression.callee.type === 'MemberExpression' && st.expression.callee.property.name === 'assign') st.expression.arguments[1].properties.forEach(p => add(p.key.name, p.value));
    else if (st.type === 'ReturnStatement') { }
    else warn(st, 'classFn stmt ' + st.type);
  }
  Object.assign(CFG.RENAME, alias);
  const s = classEmit(cls, members, ctor);
  for (const k in alias) delete CFG.RENAME[k];
  return s + 'func ' + n.id.name + '(' + ctor.map(p => '_ ' + id(p.name) + ': ' + sw(p.t)).join(', ') + ') -> ' + cls + ' { return ' + cls + '(' + ctor.map(p => id(p.name)).join(', ') + ') }\n';
}
function file(src, name) {
  FILE = name; const ast = acorn.parse(src, { ecmaVersion: 2022, locations: true });
  CURBODY = [ast]; ENV = [{}]; DEPTH = 0; let out = '', init = '';
  const realS = S;
  for (const n of ast.body) {
    if (n.type === 'VariableDeclaration' && n.declarations.length === 1 && CFG.CLASSLIT.has(n.declarations[0].id.name)) out += classLit(n.declarations[0].id.name, n.declarations[0].init);
    else if (n.type === 'FunctionDeclaration' && CFG.CLASSFN[n.id.name]) out += classFn(n);
    else if (n.type === 'VariableDeclaration' || n.type === 'FunctionDeclaration') out += S(n);
    else { DEPTH = 1; init += S(n); DEPTH = 0; }
  }
  if (init) out += 'func __init_' + name.replace(/\W/g, '_') + '() {\n' + init + '}\n';
  return out;
}
// CURBODY tracking: wrap fnDecl/closure so inferVar scans the right function
const _fnDecl = fnDecl; fnDecl = function (name, fn, nested) { CURBODY.push(fn.body); const s = _fnDecl(name, fn, nested); CURBODY.pop(); return s; };
const _closure = closure; closure = function (n, ft, wb, pad) { CURBODY.push(n.body); const s = _closure(n, ft, wb, pad); CURBODY.pop(); return s; };
const files = process.argv.slice(3), outDir = process.argv[2];
let outs = {};
for (const k in CFG.EXTRA) FIELD[k] = CFG.EXTRA[k];
for (let pass = 0; pass < 5; pass++) {
  WARN = []; FIELDSEEN.clear(); ARGP = ARGT; ARGT = {}; for (const k in VOTES) delete VOTES[k];
  for (const f of files) outs[f] = file(fs.readFileSync(f, 'utf8'), path.basename(f, '.js'));
  for (const k in VOTES) { if (CFG.FIELD[k]) continue; const v = Object.keys(VOTES[k]).filter(t => t !== '[?]'); const pri = ['F', 'S', 'R', 'V', 'X', 'Gr', 'M'].concat(v.includes('N') ? [] : ['B']); let t = null; for (const p of pri) if (v.includes(p)) { t = p; break; } if (!t) t = v.find(x => x[0] === '[') || (VOTES[k]['[?]'] ? '[R]' : null); if (t && t !== 'N') FIELD[k] = t; if (pass === 4 && v.filter(x => x !== 'N' || true).length > 1 && !(v.length === 2 && v.includes('N') && v.includes('B'))) WARN.push('field ' + k + ': ' + v.join('|') + ' -> ' + (t || 'N')); }
}
for (const f of files) fs.writeFileSync(path.join(outDir, 'G' + path.basename(f, '.js').replace(/^\d+-/, '').replace(/^./, c => c.toUpperCase()) + '.swift'), '// Generated from ' + path.basename(f) + '. Do not edit by hand.\nimport Foundation\n\n' + outs[f]);
// the bag-of-fields class every game object is an instance of
for (const k in CFG.EXTRA) { FIELDSEEN.add(k); FIELD[k] = CFG.EXTRA[k]; }
const fields = [...FIELDSEEN].filter(k => !CFG.NOFIELD.has(k) && k !== 'length').sort();
let ent = '// Generated. Every game object is one of these.\nimport Foundation\n\nfinal class Ent {\n  var __d: [String: Ent] = [:]\n  var __order: [String] = []\n';
for (const k of fields) {
  const t = FIELD[k] || 'N', p = prop(k);
  if (CFG.KEYED.has(k)) ent += '  var ' + p + ': Ent { get { return __d[' + str(k) + '] ?? NIL } set { self[' + str(k) + '] = newValue } }\n';
  else if (t === 'R') ent += '  var __' + k + ': Ent? = nil\n  var ' + p + ': Ent { get { return __' + k + ' ?? NIL } set { __' + k + ' = newValue === NIL ? nil : newValue } }\n';
  else if (CFG.TYPES[t]) ent += '  var ' + p + ': ' + CFG.TYPES[t].sw + ' = nil\n';
  else if (t === 'M') ent += '  var __' + k + ': NumMap? = nil\n  var ' + p + ': NumMap { get { if let m = __' + k + ' { return m }; let m = NumMap(); __' + k + ' = m; return m } set { __' + k + ' = newValue } }\n';
  else if (t === 'F') ent += '  var ' + p + ': ' + (CFG.FTYPE[k] || '() -> Void') + ' = ' + (CFG.FDEF[k] || '{ }') + '\n';
  else if (t === 'V') ent += '  var __' + k + ': Cv? = nil\n  var ' + p + ': Cv { get { return __' + k + ' ?? NOCV } set { __' + k + ' = newValue } }\n';
  else if (t === 'X') ent += '  var __' + k + ': Ctx? = nil\n  var ' + p + ': Ctx { get { return __' + k + ' ?? NOCTX } set { __' + k + ' = newValue } }\n';
  else ent += '  var ' + p + ': ' + sw(t) + ' = ' + nul(t) + '\n';
}
ent += '  func copyFrom(_ o: Ent) {\n    for k in o.__order { self[k] = o.__d[k] ?? NIL }\n';
for (const k of fields) { if (CFG.KEYED.has(k)) continue; const t = FIELD[k] || 'N', p = prop(k); if (t === 'N') ent += '    if o.' + p + ' != 0 { ' + p + ' = o.' + p + ' }\n'; else if (t === 'S') ent += '    if o.' + p + ' != "" { ' + p + ' = o.' + p + ' }\n'; else if (t === 'B') ent += '    if o.' + p + ' { ' + p + ' = true }\n'; else if (t === 'R') ent += '    if o.__' + k + ' != nil { __' + k + ' = o.__' + k + ' }\n'; else if (t[0] === '[') ent += '    if !o.' + p + '.isEmpty { ' + p + ' = o.' + p + ' }\n'; }
ent += '  }\n}\n';
fs.writeFileSync(path.join(outDir, 'GEnt.swift'), ent);
fs.writeFileSync(path.join(outDir, 'warn.txt'), WARN.join('\n'));
console.log('fields', fields.length, 'warnings', WARN.length);
