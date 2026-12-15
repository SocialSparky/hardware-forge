// Hardware Forge QR code encoder (not a generator: it lives in generators/lib/ so the app doesn't list it).
// Byte mode (UTF-8), versions 1-20, error correction L / M / Q / H, best mask by the standard penalty rules.
// Use:  include <lib/hf_qr.scad>
//   q = qr_encode(text, level = "M", min_version = 1, mask = -1);   // [version, size, mask, grid], or [0] if too long
//   qr_2d(q, module_size)          dark modules as 2D squares, the code's lower-left corner at the origin
//   qr_max_bytes(level, version)   how many bytes fit
// No bitwise operators in OpenSCAD, so XOR is done bit by bit.

// Generated from the QR spec tables (via segno). Versions 1-20.
// QR_BLOCKS[v-1][L,M,Q,H] = [ec codewords per block, group-1 blocks, data per block, group-2 blocks, data per block]
QR_BLOCKS = [[[7,1,19,0,0],[10,1,16,0,0],[13,1,13,0,0],[17,1,9,0,0]],[[10,1,34,0,0],[16,1,28,0,0],[22,1,22,0,0],[28,1,16,0,0]],[[15,1,55,0,0],[26,1,44,0,0],[18,2,17,0,0],[22,2,13,0,0]],[[20,1,80,0,0],[18,2,32,0,0],[26,2,24,0,0],[16,4,9,0,0]],[[26,1,108,0,0],[24,2,43,0,0],[18,2,15,2,16],[22,2,11,2,12]],[[18,2,68,0,0],[16,4,27,0,0],[24,4,19,0,0],[28,4,15,0,0]],[[20,2,78,0,0],[18,4,31,0,0],[18,2,14,4,15],[26,4,13,1,14]],[[24,2,97,0,0],[22,2,38,2,39],[22,4,18,2,19],[26,4,14,2,15]],[[30,2,116,0,0],[22,3,36,2,37],[20,4,16,4,17],[24,4,12,4,13]],[[18,2,68,2,69],[26,4,43,1,44],[24,6,19,2,20],[28,6,15,2,16]],[[20,4,81,0,0],[30,1,50,4,51],[28,4,22,4,23],[24,3,12,8,13]],[[24,2,92,2,93],[22,6,36,2,37],[26,4,20,6,21],[28,7,14,4,15]],[[26,4,107,0,0],[22,8,37,1,38],[24,8,20,4,21],[22,12,11,4,12]],[[30,3,115,1,116],[24,4,40,5,41],[20,11,16,5,17],[24,11,12,5,13]],[[22,5,87,1,88],[24,5,41,5,42],[30,5,24,7,25],[24,11,12,7,13]],[[24,5,98,1,99],[28,7,45,3,46],[24,15,19,2,20],[30,3,15,13,16]],[[28,1,107,5,108],[28,10,46,1,47],[28,1,22,15,23],[28,2,14,17,15]],[[30,5,120,1,121],[26,9,43,4,44],[28,17,22,1,23],[28,2,14,19,15]],[[28,3,113,4,114],[26,3,44,11,45],[26,17,21,4,22],[26,9,13,16,14]],[[28,3,107,5,108],[26,3,41,13,42],[30,15,24,5,25],[28,15,15,10,16]]];
QR_ALIGN = [[],[6,18],[6,22],[6,26],[6,30],[6,34],[6,22,38],[6,24,42],[6,26,46],[6,28,50],[6,30,54],[6,32,58],[6,34,62],[6,26,46,66],[6,26,48,70],[6,26,50,74],[6,30,54,78],[6,30,56,82],[6,30,58,86],[6,34,62,90]];
QR_FORMAT = [21522,20773,24188,23371,17913,16590,20375,19104,30660,29427,32170,30877,26159,25368,27713,26998,5769,5054,7399,6608,1890,597,3340,2107,13663,12392,16177,14854,9396,8579,11994,11245];   // index (level bits << 3) | mask, level bits L=1 M=0 Q=3 H=2
QR_VERSION_INFO = [31892,34236,39577,42195,48118,51042,55367,58893,63784,68472,70749,76311,79154,84390];   // versions 7 and up
QR_EXP = [1,2,4,8,16,32,64,128,29,58,116,232,205,135,19,38,76,152,45,90,180,117,234,201,143,3,6,12,24,48,96,192,157,39,78,156,37,74,148,53,106,212,181,119,238,193,159,35,70,140,5,10,20,40,80,160,93,186,105,210,185,111,222,161,95,190,97,194,153,47,94,188,101,202,137,15,30,60,120,240,253,231,211,187,107,214,177,127,254,225,223,163,91,182,113,226,217,175,67,134,17,34,68,136,13,26,52,104,208,189,103,206,129,31,62,124,248,237,199,147,59,118,236,197,151,51,102,204,133,23,46,92,184,109,218,169,79,158,33,66,132,21,42,84,168,77,154,41,82,164,85,170,73,146,57,114,228,213,183,115,230,209,191,99,198,145,63,126,252,229,215,179,123,246,241,255,227,219,171,75,150,49,98,196,149,55,110,220,165,87,174,65,130,25,50,100,200,141,7,14,28,56,112,224,221,167,83,166,81,162,89,178,121,242,249,239,195,155,43,86,172,69,138,9,18,36,72,144,61,122,244,245,247,243,251,235,203,139,11,22,44,88,176,125,250,233,207,131,27,54,108,216,173,71,142];
QR_LOG = [0,0,1,25,2,50,26,198,3,223,51,238,27,104,199,75,4,100,224,14,52,141,239,129,28,193,105,248,200,8,76,113,5,138,101,47,225,36,15,33,53,147,142,218,240,18,130,69,29,181,194,125,106,39,249,185,201,154,9,120,77,228,114,166,6,191,139,98,102,221,48,253,226,152,37,179,16,145,34,136,54,208,148,206,143,150,219,189,241,210,19,92,131,56,70,64,30,66,182,163,195,72,126,110,107,58,40,84,250,133,186,61,202,94,155,159,10,21,121,43,78,212,229,172,115,243,167,87,7,112,192,247,140,128,99,13,103,74,222,237,49,197,254,24,227,165,153,119,38,184,180,124,17,68,146,217,35,32,137,46,55,63,209,91,149,188,207,205,144,135,151,178,220,252,190,97,242,86,211,171,20,42,93,158,132,60,57,83,71,109,65,162,31,45,67,216,183,123,164,118,196,23,73,236,127,12,111,246,108,161,59,82,41,157,85,170,251,96,134,177,187,204,62,90,203,89,95,176,156,169,160,81,11,245,22,235,122,117,44,215,79,174,213,233,230,231,173,232,116,214,244,234,168,80,88,175];
QR_GEN = [[7,[87,229,146,149,238,102,21]],[10,[251,67,46,61,118,70,64,94,32,45]],[13,[74,152,176,100,86,100,106,104,130,218,206,140,78]],[15,[8,183,61,91,202,37,51,58,58,237,140,124,5,99,105]],[16,[120,104,107,109,102,161,76,3,91,191,147,169,182,194,225,120]],[17,[43,139,206,78,43,239,123,206,214,147,24,99,150,39,243,163,136]],[18,[215,234,158,94,184,97,118,170,79,187,152,148,252,179,5,98,96,153]],[20,[17,60,79,50,61,163,26,187,202,180,221,225,83,239,156,164,212,212,188,190]],[22,[210,171,247,242,93,230,14,109,221,53,200,74,8,172,98,80,219,134,160,105,165,231]],[24,[229,121,135,48,211,117,251,126,159,180,169,152,192,226,228,218,111,0,117,232,87,96,227,21]],[26,[173,125,158,2,103,182,118,17,145,201,111,28,165,53,161,21,245,142,13,102,48,227,153,145,218,70]],[28,[168,223,200,104,224,234,108,180,110,190,195,147,205,27,232,201,21,43,245,87,42,195,212,119,242,37,9,123]],[30,[41,173,145,152,216,31,179,182,50,48,110,86,239,96,222,125,42,173,226,193,224,130,156,37,251,216,238,40,192,180]]];   // [degree, logs]

QR_LEVEL_BITS = [1, 0, 3, 2];                       // L, M, Q, H as written in the format info
function qr_level_index(l) = l == "L" ? 0 : l == "Q" ? 2 : l == "H" ? 3 : 1;
function qr_sum(v) = len(v) == 0 ? 0 : [for (x = v) 1] * v;
function qr_bit(v, i) = floor(v / pow(2, i)) % 2;
function qr_bits(v, n) = [for (i = [n - 1 : -1 : 0]) qr_bit(v, i)];
function qr_xor(a, b) = qr_sum([for (i = [0 : 7]) ((qr_bit(a, i) + qr_bit(b, i)) % 2) * pow(2, i)]);

// ---- text to bytes (UTF-8)
function qr_cp(c) = c < 128 ? [c] : c < 2048 ? [192 + floor(c / 64), 128 + c % 64] :
    c < 65536 ? [224 + floor(c / 4096), 128 + floor(c / 64) % 64, 128 + c % 64] :
    [240 + floor(c / 262144), 128 + floor(c / 4096) % 64, 128 + floor(c / 64) % 64, 128 + c % 64];
function qr_utf8(s) = [for (ch = s) each qr_cp(ord(ch))];

// ---- capacity and version
function qr_datacw(v, li) = let(b = QR_BLOCKS[v - 1][li]) b[1] * b[2] + b[3] * b[4];
function qr_ccbits(v) = v < 10 ? 8 : 16;
function qr_max_bytes(level, v) = floor((8 * qr_datacw(v, qr_level_index(level)) - 4 - qr_ccbits(v)) / 8);
function qr_pick_version(li, nbytes, minv) =
    let(c = [for (v = [max(1, min(minv, 20)) : 20]) if (4 + qr_ccbits(v) + 8 * nbytes <= 8 * qr_datacw(v, li)) v]) len(c) > 0 ? c[0] : 0;

// ---- data codewords (mode, count, data, terminator, padding)
function qr_byte_at(b, i) = qr_sum([for (k = [0 : 7]) b[i + k] * pow(2, 7 - k)]);
function qr_codewords(bytes, v, li) = let(
    n = qr_datacw(v, li), cap = 8 * n,
    b0 = concat([0, 1, 0, 0], qr_bits(len(bytes), qr_ccbits(v)), [for (x = bytes) each qr_bits(x, 8)]),
    b1 = concat(b0, [for (i = [0 : 1 : min(4, cap - len(b0)) - 1]) 0]),
    b2 = concat(b1, [for (i = [0 : 1 : (8 - len(b1) % 8) % 8 - 1]) 0]),
    cw = [for (i = [0 : 8 : len(b2) - 1]) qr_byte_at(b2, i)])
    concat(cw, [for (i = [0 : 1 : n - len(cw) - 1]) i % 2 == 0 ? 236 : 17]);

// ---- Reed-Solomon error correction
function qr_gen(deg) = [for (e = QR_GEN) if (e[0] == deg) e[1]][0];
function qr_rs(data, deg) = qr_rs_r(data, qr_gen(deg), [for (i = [1 : deg]) 0], 0);
function qr_rs_r(d, g, r, i) = i == len(d) ? r :
    let(f = qr_xor(d[i], r[0]), sh = concat([for (j = [1 : len(r) - 1]) r[j]], [0]))
    qr_rs_r(d, g, f == 0 ? sh : [for (j = [0 : len(r) - 1]) qr_xor(sh[j], QR_EXP[(QR_LOG[f] + g[j]) % 255])], i + 1);

// ---- blocks, interleaving, final bit stream
function qr_stream(cw, v, li) = let(
    b = QR_BLOCKS[v - 1][li], ec = b[0], nb = b[1] + b[3],
    blocks = [for (k = [0 : nb - 1]) let(st = k < b[1] ? k * b[2] : b[1] * b[2] + (k - b[1]) * b[4], ln = k < b[1] ? b[2] : b[4])
              [for (i = [0 : ln - 1]) cw[st + i]]],
    ecs = [for (bl = blocks) qr_rs(bl, ec)],
    mx = max(b[2], b[4]),
    inter = concat([for (i = [0 : mx - 1]) for (bl = blocks) if (i < len(bl)) bl[i]], [for (i = [0 : ec - 1]) for (e = ecs) e[i]]))
    [for (x = inter) each qr_bits(x, 8)];

// ---- the symbol
function qr_size(v) = 17 + 4 * v;
function qr_aligns(v) = let(a = QR_ALIGN[v - 1], n = qr_size(v))
    [for (r = a) for (c = a) if (!((r < 9 && c < 9) || (r < 9 && c > n - 10) || (r > n - 10 && c < 9))) [r, c]];
function qr_isfunc(r, c, n, al, v) = (r < 9 && c < 9) || (r < 9 && c >= n - 8) || (r >= n - 8 && c < 9) || r == 6 || c == 6 ||
    (v >= 7 && ((r < 6 && c >= n - 11 && c < n - 8) || (c < 6 && r >= n - 11 && r < n - 8))) ||
    len([for (a = al) if (abs(r - a[0]) <= 2 && abs(c - a[1]) <= 2) 1]) > 0;
// format-info bit number at (r, c), or -1
function qr_fmt_index(r, c, n) =
    (c == 8 && r <= 5) ? r : (r == 7 && c == 8) ? 6 : (r == 8 && c == 8) ? 7 : (r == 8 && c == 7) ? 8 :
    (r == 8 && c <= 5) ? 14 - c : (r == 8 && c >= n - 8) ? n - 1 - c : (c == 8 && r >= n - 7) ? r - (n - 15) : -1;
function qr_finder(dr, dc) = let(d = max(abs(dr - 3), abs(dc - 3))) d == 2 ? 0 : d <= 3 ? 1 : 0;
// value of a function module, apart from the format info
function qr_fval(r, c, n, al, v) =
    (r == n - 8 && c == 8) ? 1 :                                                           // dark module
    (r < 7 && c < 7) ? qr_finder(r, c) :
    (r < 7 && c >= n - 7) ? qr_finder(r, c - (n - 7)) :
    (r >= n - 7 && c < 7) ? qr_finder(r - (n - 7), c) :
    (v >= 7 && r < 6 && c >= n - 11 && c < n - 8) ? qr_bit(QR_VERSION_INFO[v - 7], 3 * r + c - (n - 11)) :
    (v >= 7 && c < 6 && r >= n - 11 && r < n - 8) ? qr_bit(QR_VERSION_INFO[v - 7], 3 * c + r - (n - 11)) :
    r == 6 ? (c % 2 == 0 ? 1 : 0) : c == 6 ? (r % 2 == 0 ? 1 : 0) :                        // timing
    ((r < 9 && c < 9) || (r < 9 && c >= n - 8) || (r >= n - 8 && c < 9)) ? 0 :            // separators
    let(a = [for (p = al) if (abs(r - p[0]) <= 2 && abs(c - p[1]) <= 2) max(abs(r - p[0]), abs(c - p[1]))]) (a[0] == 1 ? 0 : 1);
function qr_maskbit(m, r, c) =
    m == 0 ? (r + c) % 2 == 0 : m == 1 ? r % 2 == 0 : m == 2 ? c % 3 == 0 : m == 3 ? (r + c) % 3 == 0 :
    m == 4 ? (floor(c / 3) + floor(r / 2)) % 2 == 0 : m == 5 ? (r * c) % 2 + (r * c) % 3 == 0 :
    m == 6 ? ((r * c) % 2 + (r * c) % 3) % 2 == 0 : ((r + c) % 2 + (r * c) % 3) % 2 == 0;

// ---- penalty rules (lower is better)
function qr_pen_line(L) = let(n = len(L),
        w = [for (i = [0 : n - 5]) (L[i] == L[i + 1] && L[i] == L[i + 2] && L[i] == L[i + 3] && L[i] == L[i + 4]) ? 1 : 0],
        p1 = qr_sum(w) + 2 * qr_sum([for (i = [0 : n - 5]) (w[i] == 1 && (i == 0 || L[i - 1] != L[i])) ? 1 : 0]),
        Z = concat([0, 0, 0, 0], L, [0, 0, 0, 0]),
        A = [1, 0, 1, 1, 1, 0, 1, 0, 0, 0, 0], B = [0, 0, 0, 0, 1, 0, 1, 1, 1, 0, 1],
        p3 = qr_sum([for (i = [0 : len(Z) - 11]) let(s = [for (k = [0 : 10]) Z[i + k]]) (s == A ? 1 : 0) + (s == B ? 1 : 0)]))
    p1 + 40 * p3;
function qr_penalty(G) = let(n = len(G), T = [for (c = [0 : n - 1]) [for (r = [0 : n - 1]) G[r][c]]],
        p2 = qr_sum([for (r = [0 : n - 2]) for (c = [0 : n - 2]) let(x = G[r][c])
                     (x == G[r][c + 1] && x == G[r + 1][c] && x == G[r + 1][c + 1]) ? 3 : 0]),
        dark = qr_sum([for (row = G) qr_sum(row)]))
    qr_sum([for (row = G) qr_pen_line(row)]) + qr_sum([for (col = T) qr_pen_line(col)]) + p2 +
    10 * floor(abs(dark * 100 / (n * n) - 50) / 5);

// ---- everything together
function qr_encode(text, level = "M", min_version = 1, mask = -1) = let(
    li = qr_level_index(level), bytes = qr_utf8(text), v = qr_pick_version(li, len(bytes), min_version))
    v == 0 ? [0] : let(
    n = qr_size(v), al = qr_aligns(v),
    bits = qr_stream(qr_codewords(bytes, v, li), v, li),
    F = [for (r = [0 : n - 1]) [for (c = [0 : n - 1]) qr_isfunc(r, c, n, al, v)]],
    FV = [for (r = [0 : n - 1]) [for (c = [0 : n - 1]) F[r][c] ? qr_fval(r, c, n, al, v) : 0]],
    FI = [for (r = [0 : n - 1]) [for (c = [0 : n - 1]) F[r][c] ? qr_fmt_index(r, c, n) : -1]],
    // data cells in placement order: column pairs from the right, zig-zagging up and down, skipping column 6
    rights = concat([for (x = [n - 1 : -2 : 8]) x], [5, 3, 1]),
    P = [for (rt = rights) let(up = floor((rt + 1) / 2) % 2 == 0) for (vt = [0 : n - 1]) for (j = [0, 1])
            let(x = rt - j, y = up ? n - 1 - vt : vt) if (!F[y][x]) y * n + x],
    IDX = search([for (k = [0 : n * n - 1]) k], P, 1),
    D = [for (r = [0 : n - 1]) [for (c = [0 : n - 1]) let(s = IDX[r * n + c], k = is_num(s) ? s : -1) k >= 0 && k < len(bits) ? bits[k] : 0]],
    grid = function(m) let(fmt = QR_FORMAT[QR_LEVEL_BITS[li] * 8 + m])
        [for (r = [0 : n - 1]) [for (c = [0 : n - 1])
            F[r][c] ? (FI[r][c] >= 0 ? qr_bit(fmt, FI[r][c]) : FV[r][c]) : (qr_maskbit(m, r, c) ? 1 - D[r][c] : D[r][c])]],
    pens = mask >= 0 ? [] : [for (m = [0 : 7]) qr_penalty(grid(m))],
    best = mask >= 0 ? mask : [for (m = [0 : 7]) if (pens[m] == min(pens)) m][0])
    [v, n, best, grid(best)];

// dark modules as squares; rows merged into runs to keep the geometry light
module qr_2d(q, ms = 1) {
    if (q[0] > 0) {
        n = q[1]; G = q[3];
        for (r = [0 : n - 1]) let(row = G[r])
            for (c = [0 : n - 1]) if (row[c] == 1 && (c == 0 || row[c - 1] == 0))
                let(z = [for (k = [c : n - 1]) if (row[k] == 0) k], run = (len(z) > 0 ? z[0] : n) - c)
                translate([c * ms, (n - 1 - r) * ms]) square([run * ms + 0.001, ms + 0.001]);
    }
}
