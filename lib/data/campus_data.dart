import 'dart:ui';

// ═══════════════════════════════════════════════════════════════
// CAMPUS DATA — derived from map.html reference layout
// 3 floors: F Block (1st), S Block (2nd), T Block (3rd)
// Connected by staircases between floors
// ═══════════════════════════════════════════════════════════════

/// All room positions as pixel coordinates on the virtual map canvas.
const double mapHorizontalInset = 640;

final Map<String, Offset> _rawRoomPositions = {
  // ───────────── F BLOCK — MAIN CORRIDOR (y = 200) ─────────────
  'F1': const Offset(100, 200),
  'F2': const Offset(220, 200),
  'F3': const Offset(340, 200),
  'F4': const Offset(460, 200),
  'F5': const Offset(580, 200),
  'F6': const Offset(700, 200),
  'F7': const Offset(820, 200),
  'F8': const Offset(940, 200),
  'F9': const Offset(1060, 200),
  'Restroom': const Offset(1180, 200),
  'Museum': const Offset(1300, 200),
  'Lab IV': const Offset(1420, 200),
  'Lab V': const Offset(1540, 200),
  'Lab VI': const Offset(1660, 200),
  'Lab VII': const Offset(1780, 200),
  'Lab VIII': const Offset(1900, 200),
  'UPS': const Offset(2020, 200),
  'Lab III': const Offset(2140, 200),
  'Lab II': const Offset(2260, 200),

  // F BLOCK — RIGHT CLUSTER (F10-F12, vertical below Lab II)
  'F10': const Offset(2410, 300),
  'F11': const Offset(2410, 400),
  'F12': const Offset(2410, 500),

  // F5 branch (downward)
  'PG History Dept': const Offset(580, 340),

  // F6 branch (downward chain)
  'Maths Lab': const Offset(700, 340),
  'Commerce Dept (Aided)': const Offset(700, 460),
  'Tamil Dept': const Offset(700, 580),

  // Museum branch (downward chain)
  'Maths Dept': const Offset(1300, 340),
  'PG Research Lab': const Offset(1300, 450),
  'Physics Lab': const Offset(1300, 560),
  'Physics Dept': const Offset(1300, 670),

  // ───────── STAIRCASE NODES (F ↔ S) ─────────
  'F3-F4 Staircase (↑)': const Offset(400, 490),
  'S3-S4 Staircase (↓)': const Offset(400, 600),
  'F6 Staircase (↑)': const Offset(750, 490),
  'S7 Staircase (↓)': const Offset(750, 600),
  'F8 Staircase (↑)': const Offset(990, 490),
  'S13 Staircase (↓)': const Offset(990, 600),

  // ───────────── S BLOCK — MAIN CORRIDOR (y = 750) ─────────────
  'S1': const Offset(100, 750),
  'S2': const Offset(220, 750),
  'S3': const Offset(340, 750),
  'S4': const Offset(460, 750),
  'S5': const Offset(580, 750),
  'S6': const Offset(700, 750),
  'S7': const Offset(820, 750),
  'S8': const Offset(940, 750),
  'S9': const Offset(1060, 750),
  'S10': const Offset(1180, 750),
  'S11': const Offset(1300, 750),
  'S12': const Offset(1420, 750),
  'S13': const Offset(1540, 750),
  'S14': const Offset(1660, 750),
  'S15': const Offset(1780, 750),
  'S16': const Offset(1900, 750),
  'S17': const Offset(2020, 750),
  'S18': const Offset(2140, 750),
  'S19': const Offset(2260, 750),
  'S20': const Offset(2380, 750),
  'S21': const Offset(2500, 750),
  'S22': const Offset(2620, 750),
  'S23': const Offset(2740, 750),
  'S24': const Offset(2860, 750),
  'S25': const Offset(2980, 750),
  'S26': const Offset(3100, 750),
  'S27': const Offset(3220, 750),
  'S28': const Offset(3340, 750),
  'S29': const Offset(3460, 750),

  // S15 branch (downward)
  'CS Lab': const Offset(1780, 890),
  'Zoology Lab': const Offset(1780, 1010),
  'Zoology Dept': const Offset(1780, 1130),

  // S29 branch (downward)
  'Dept of Commerce': const Offset(3460, 890),
  'S30': const Offset(3460, 990),
  'S31': const Offset(3460, 1070),
  'S32': const Offset(3460, 1150),

  // S BLOCK — WEST CLUSTER (below S15-S16 area)
  'S33': const Offset(1680, 1010),
  'S34': const Offset(1580, 1010),
  'S35': const Offset(1480, 1010),
  'S36': const Offset(1380, 1010),
  'S37': const Offset(1280, 1010),
  'S38': const Offset(1180, 1010),
  'S39': const Offset(1080, 1010),
  'S40': const Offset(980, 1010),

  // Zoology branch — left from Zoology Dept
  'Image Processing Lab': const Offset(1630, 1130),
  'S41': const Offset(1480, 1130),
  'S42': const Offset(1330, 1130),
  'S43': const Offset(1180, 1130),

  // S43 further branch (downward)
  'Seminar Hall': const Offset(1180, 1260),
  'Library': const Offset(1180, 1400),
  'Botany Dept': const Offset(1180, 1500),

  // ───────── STAIRCASE NODES (S ↔ T) ─────────
  'S4-T4 Staircase (↑)': const Offset(460, 1060),
  'T4 Staircase (↓)': const Offset(460, 1180),
  'S22-T21 Staircase (↑)': const Offset(2620, 1060),
  'T21 Staircase (↓)': const Offset(2620, 1180),
  'S29-T28 Staircase (↑)': const Offset(3460, 1060),
  'T28 Staircase (↓)': const Offset(3460, 1180),

  // ───────────── T BLOCK — MAIN CORRIDOR (y = 1350) ─────────────
  'T01': const Offset(100, 1350),
  'T02': const Offset(220, 1350),
  'T03': const Offset(340, 1350),
  'T04': const Offset(460, 1350),
  'T05': const Offset(580, 1350),
  'T06': const Offset(700, 1350),
  'T07': const Offset(820, 1350),
  'T08': const Offset(940, 1350),
  'T09': const Offset(1060, 1350),
  'T10': const Offset(1180, 1350),
  'T11': const Offset(1300, 1350),
  'T12': const Offset(1420, 1350),
  'T13': const Offset(1540, 1350),
  'T14': const Offset(1660, 1350),
  'T15': const Offset(1780, 1350),
  'T16': const Offset(1900, 1350),
  'T17': const Offset(2020, 1350),
  'T18': const Offset(2140, 1350),
  'T19': const Offset(2260, 1350),
  'T20': const Offset(2380, 1350),
  'T21': const Offset(2500, 1350),
  'T22': const Offset(2620, 1350),
  'T23': const Offset(2740, 1350),
  'T24': const Offset(2860, 1350),
  'T25': const Offset(2980, 1350),
  'T26': const Offset(3100, 1350),
  'T27': const Offset(3220, 1350),
  'T28': const Offset(3340, 1350),

  // T28 vertical down (T29-T33)
  'T29': const Offset(3340, 1450),
  'T30': const Offset(3340, 1550),
  'T31': const Offset(3340, 1650),
  'T32': const Offset(3340, 1750),
  'T33': const Offset(3340, 1850),

  // T33 horizontal left (T34-T41)
  'T34': const Offset(3140, 1850),
  'T35': const Offset(2940, 1850),
  'T36': const Offset(2740, 1850),
  'T37': const Offset(2540, 1850),
  'T38': const Offset(2340, 1850),
  'T39': const Offset(2140, 1850),
  'T40': const Offset(1940, 1850),
  'T41': const Offset(1740, 1850),

  // T14 vertical down (T42-T46)
  'T42': const Offset(1660, 1470),
  'T43': const Offset(1660, 1580),
  'T44': const Offset(1660, 1690),
  'T45': const Offset(1660, 1800),
  'T46': const Offset(1660, 1910),

  // T43 left extension (T47-T50)
  'T47': const Offset(1460, 1580),
  'T48': const Offset(1260, 1580),
  'T49': const Offset(1060, 1580),
  'T50': const Offset(860, 1580),

  // PG Department of Mathematics (near T18)
  'PG Maths Dept': const Offset(2140, 1500),
  'Maths Research Lab': const Offset(2290, 1500),
  'Maths Library': const Offset(2140, 1600),
  'Maths Faculty Room': const Offset(2290, 1600),
};

final Map<String, Offset> roomPositions = _rawRoomPositions.map(
  (key, value) => MapEntry(key, Offset(value.dx + mapHorizontalInset, value.dy)),
);

/// Adjacency graph — every edge is bidirectional.
final Map<String, List<String>> adjacencyGraph = {
  // ── F BLOCK MAIN CORRIDOR ──
  'F1': ['F2'],
  'F2': ['F1', 'F3'],
  'F3': ['F2', 'F4', 'F3-F4 Staircase (↑)'],
  'F4': ['F3', 'F5', 'F3-F4 Staircase (↑)'],
  'F5': ['F4', 'F6', 'PG History Dept'],
  'F6': ['F5', 'F7', 'Maths Lab', 'F6 Staircase (↑)'],
  'F7': ['F6', 'F8'],
  'F8': ['F7', 'F9', 'F8 Staircase (↑)'],
  'F9': ['F8', 'Restroom'],
  'Restroom': ['F9', 'Museum'],
  'Museum': ['Restroom', 'Lab IV', 'Maths Dept'],
  'Lab IV': ['Museum', 'Lab V'],
  'Lab V': ['Lab IV', 'Lab VI'],
  'Lab VI': ['Lab V', 'Lab VII'],
  'Lab VII': ['Lab VI', 'Lab VIII'],
  'Lab VIII': ['Lab VII', 'UPS'],
  'UPS': ['Lab VIII', 'Lab III'],
  'Lab III': ['UPS', 'Lab II', 'F10'],
  'Lab II': ['Lab III', 'F10'],

  // F BLOCK RIGHT CLUSTER
  'F10': ['Lab III', 'Lab II', 'F11'],
  'F11': ['F10', 'F12'],
  'F12': ['F11'],

  // F5 branch
  'PG History Dept': ['F5'],

  // F6 vertical chain
  'Maths Lab': ['F6', 'Commerce Dept (Aided)'],
  'Commerce Dept (Aided)': ['Maths Lab', 'Tamil Dept'],
  'Tamil Dept': ['Commerce Dept (Aided)'],

  // Museum vertical chain
  'Maths Dept': ['Museum', 'PG Research Lab'],
  'PG Research Lab': ['Maths Dept', 'Physics Lab'],
  'Physics Lab': ['PG Research Lab', 'Physics Dept'],
  'Physics Dept': ['Physics Lab'],

  // ── STAIRCASES F ↔ S ──
  'F3-F4 Staircase (↑)': ['F3', 'F4', 'S3-S4 Staircase (↓)'],
  'S3-S4 Staircase (↓)': ['F3-F4 Staircase (↑)', 'S3', 'S4'],
  'F6 Staircase (↑)': ['F6', 'S7 Staircase (↓)'],
  'S7 Staircase (↓)': ['F6 Staircase (↑)', 'S7'],
  'F8 Staircase (↑)': ['F8', 'S13 Staircase (↓)'],
  'S13 Staircase (↓)': ['F8 Staircase (↑)', 'S13'],

  // ── S BLOCK MAIN CORRIDOR ──
  'S1': ['S2'],
  'S2': ['S1', 'S3'],
  'S3': ['S2', 'S4', 'S3-S4 Staircase (↓)'],
  'S4': ['S3', 'S5', 'S3-S4 Staircase (↓)', 'S4-T4 Staircase (↑)'],
  'S5': ['S4', 'S6'],
  'S6': ['S5', 'S7'],
  'S7': ['S6', 'S8', 'S7 Staircase (↓)'],
  'S8': ['S7', 'S9'],
  'S9': ['S8', 'S10'],
  'S10': ['S9', 'S11'],
  'S11': ['S10', 'S12'],
  'S12': ['S11', 'S13'],
  'S13': ['S12', 'S14', 'S13 Staircase (↓)'],
  'S14': ['S13', 'S15'],
  'S15': ['S14', 'S16', 'CS Lab'],
  'S16': ['S15', 'S17'],
  'S17': ['S16', 'S18'],
  'S18': ['S17', 'S19'],
  'S19': ['S18', 'S20'],
  'S20': ['S19', 'S21'],
  'S21': ['S20', 'S22'],
  'S22': ['S21', 'S23', 'S22-T21 Staircase (↑)'],
  'S23': ['S22', 'S24'],
  'S24': ['S23', 'S25'],
  'S25': ['S24', 'S26'],
  'S26': ['S25', 'S27'],
  'S27': ['S26', 'S28'],
  'S28': ['S27', 'S29'],
  'S29': ['S28', 'Dept of Commerce', 'S29-T28 Staircase (↑)'],

  // S15 branch
  'CS Lab': ['S15', 'Zoology Lab'],
  'Zoology Lab': ['CS Lab', 'Zoology Dept'],
  'Zoology Dept': ['Zoology Lab', 'Image Processing Lab'],

  // Zoology Dept → left branch
  'Image Processing Lab': ['Zoology Dept', 'S41'],
  'S41': ['Image Processing Lab', 'S42'],
  'S42': ['S41', 'S43'],
  'S43': ['S42', 'Seminar Hall'],

  // S43 downward
  'Seminar Hall': ['S43', 'Library'],
  'Library': ['Seminar Hall', 'Botany Dept'],
  'Botany Dept': ['Library'],

  // S29 branch
  'Dept of Commerce': ['S29', 'S30'],
  'S30': ['Dept of Commerce', 'S31'],
  'S31': ['S30', 'S32'],
  'S32': ['S31'],

  // S BLOCK WEST CLUSTER
  'S33': ['Zoology Lab', 'S34'],
  'S34': ['S33', 'S35'],
  'S35': ['S34', 'S36'],
  'S36': ['S35', 'S37'],
  'S37': ['S36', 'S38'],
  'S38': ['S37', 'S39'],
  'S39': ['S38', 'S40'],
  'S40': ['S39'],

  // ── STAIRCASES S ↔ T ──
  'S4-T4 Staircase (↑)': ['S4', 'T4 Staircase (↓)'],
  'T4 Staircase (↓)': ['S4-T4 Staircase (↑)', 'T04'],
  'S22-T21 Staircase (↑)': ['S22', 'T21 Staircase (↓)'],
  'T21 Staircase (↓)': ['S22-T21 Staircase (↑)', 'T21'],
  'S29-T28 Staircase (↑)': ['S29', 'T28 Staircase (↓)'],
  'T28 Staircase (↓)': ['S29-T28 Staircase (↑)', 'T28'],

  // ── T BLOCK MAIN CORRIDOR (T01-T28) ──
  'T01': ['T02'],
  'T02': ['T01', 'T03'],
  'T03': ['T02', 'T04'],
  'T04': ['T03', 'T05', 'T4 Staircase (↓)'],
  'T05': ['T04', 'T06'],
  'T06': ['T05', 'T07'],
  'T07': ['T06', 'T08'],
  'T08': ['T07', 'T09'],
  'T09': ['T08', 'T10'],
  'T10': ['T09', 'T11'],
  'T11': ['T10', 'T12'],
  'T12': ['T11', 'T13'],
  'T13': ['T12', 'T14'],
  'T14': ['T13', 'T15', 'T42'],
  'T15': ['T14', 'T16'],
  'T16': ['T15', 'T17'],
  'T17': ['T16', 'T18'],
  'T18': ['T17', 'T19', 'PG Maths Dept'],
  'T19': ['T18', 'T20'],
  'T20': ['T19', 'T21'],
  'T21': ['T20', 'T22', 'T21 Staircase (↓)'],
  'T22': ['T21', 'T23'],
  'T23': ['T22', 'T24'],
  'T24': ['T23', 'T25'],
  'T25': ['T24', 'T26'],
  'T26': ['T25', 'T27'],
  'T27': ['T26', 'T28'],
  'T28': ['T27', 'T29', 'T28 Staircase (↓)'],

  // T28 vertical down
  'T29': ['T28', 'T30'],
  'T30': ['T29', 'T31'],
  'T31': ['T30', 'T32'],
  'T32': ['T31', 'T33'],
  'T33': ['T32', 'T34'],

  // T33 horizontal left
  'T34': ['T33', 'T35'],
  'T35': ['T34', 'T36'],
  'T36': ['T35', 'T37'],
  'T37': ['T36', 'T38'],
  'T38': ['T37', 'T39'],
  'T39': ['T38', 'T40'],
  'T40': ['T39', 'T41'],
  'T41': ['T40'],

  // T14 vertical down
  'T42': ['T14', 'T43'],
  'T43': ['T42', 'T44', 'T47'],
  'T44': ['T43', 'T45'],
  'T45': ['T44', 'T46'],
  'T46': ['T45'],

  // T43 left extension
  'T47': ['T43', 'T48'],
  'T48': ['T47', 'T49'],
  'T49': ['T48', 'T50'],
  'T50': ['T49'],

  // PG Maths cluster
  'PG Maths Dept': ['T18', 'Maths Research Lab', 'Maths Library'],
  'Maths Research Lab': ['PG Maths Dept', 'Maths Faculty Room'],
  'Maths Library': ['PG Maths Dept', 'Maths Faculty Room'],
  'Maths Faculty Room': ['Maths Research Lab', 'Maths Library'],
};

/// Classroom names — room code → descriptive name shown as subtitle.
final Map<String, String> classroomNames = {
  'F1': 'I M.A English',
  'F2': 'II M.A English',
  'F3': 'Research Mathematics',
  'F4': 'III B.A English',
  'F5': 'II M.A History',
  'F6': 'I M.A History',
  'F7': 'I M.Com',
  'F8': 'II M.Com',
  'F9': 'I M.Sc Chemistry',
  'F10': 'III B.Sc CS',
  'F11': 'II B.Sc CS',
  'F12': 'I B.Sc CS',
  'S1': 'I B.A English Lit',
  'S2': 'II B.A English Lit',
  'S3': 'I B.Sc Bio Chemistry',
  'S4': 'II B.Sc Bio Chemistry',
  'S5': 'III B.A History',
  'S6': 'II B.A History',
  'S7': 'I B.A History',
  'S8': 'I B.Sc Mathematics',
  'S9': 'II B.Sc Mathematics',
  'S10': 'III B.Sc Mathematics',
  'S11': 'I B.Com',
  'S12': 'II B.Com',
  'S13': 'III B.Com',
  'S14': 'I BCA',
  'S15': 'II BCA',
  'S16': 'III BCA',
  'S17': 'I M.Sc CS',
  'S18': 'I B.Com A&F',
  'S19': 'I B.Com E-Commerce',
  'S20': 'I B.Com (SF) B',
  'S21': 'III B.Sc CS CyberSec',
  'S22': 'III B.Com B&I',
  'S23': 'III B.Com (PA)',
  'S24': 'II B.Sc IT',
  'S25': 'II B.Sc IOT',
  'S26': 'III B.Sc CS AI',
  'S27': 'I B.Sc (CT)',
  'S28': 'III B.Com (CA) B',
  'S29': 'II B.Com (SF) B',
  'S30': 'III B.Com (SF) B',
  'S31': 'I M.Com (CA)',
  'S32': 'II M.Com (CA)',
  'S33': 'I M.Com (SF)',
  'S34': 'II M.Com (SF)',
  'S35': 'I M.Sc Mathematics',
  'S36': 'III B.Sc CS (DA)',
  'S37': 'II M.Sc Chemistry',
  'S38': 'Research CS',
  'S39': 'I B.Sc CS Cognitive',
  'S40': 'Director of MCA',
  'S41': 'III B.Sc Zoology',
  'S42': 'II B.Sc Chemistry',
  'S43': 'II B.Sc Botany',
  'T01': 'I B.Com Co-op',
  'T02': 'II B.Com Co-op',
  'T03': 'Dept of Co-op',
  'T04': 'III B.Com Co-op',
  'T05': 'I BBA (A)',
  'T06': 'II BBA (A)',
  'T07': 'II BBA (CA)',
  'T08': 'I B.Sc CS (A)',
  'T09': 'II B.Sc CS (A)',
  'T10': 'III B.Sc CS (A)',
  'T11': 'I B.Sc CS (SF) B',
  'T12': 'II B.Sc CS (SF) B',
  'T13': 'III B.Sc CS (SF) B',
  'T14': 'III B.Sc IT',
  'T15': 'III B.Com Accounting',
  'T16': 'II B.Com Accounting',
  'T17': 'II B.Sc (CT)',
  'T18': 'III B.Sc (CT)',
  'T19': 'II B.Sc CS CyberSec',
  'T20': 'I B.Sc CS CyberSec',
  'T21': 'II B.Sc CS (DA)',
  'T22': 'I B.Sc CS (DA)',
  'T23': 'III B.Sc CS Cognitive',
  'T24': 'II M.Sc Maths (A)',
  'T25': 'I B.Sc Maths',
  'T26': 'I B.Com (DA)',
  'T27': 'II B.Com (PA)',
  'T28': 'I B.Sc IoT',
  'T29': 'III B.Sc IoT',
  'T30': 'II B.Com E-Commerce',
  'T31': 'III B.Com E-Commerce',
  'T32': 'I B.Com Banking',
  'T33': 'II B.Com Banking',
  'T34': 'I B.Com (SF) A',
  'T35': 'II B.Com (SF) A',
  'T36': 'Dept Acct & Finance',
  'T37': 'III B.Com (SF) A',
  'T38': 'II B.Sc CS AI',
  'T39': 'I B.Sc CS AI',
  'T40': 'Dept of Zoology',
  'T41': 'I MCA',
  'T42': 'I B.Sc Geography',
  'T43': 'I B.Sc Physics',
  'T44': 'III B.Sc Geography',
  'T45': 'I B.Sc IT',
  'T46': 'II M.Sc CS',
  'T47': 'I B.Sc Zoology',
  'T48': 'II B.Sc Zoology',
  'T49': 'I B.Sc Chemistry',
  'T50': 'II M.Sc Zoology',
};

/// Sorted list of all room names for dropdown menus.
final List<String> allRoomNames = roomPositions.keys.toList()..sort();

/// Returns which block a room belongs to.
String blockOf(String room) {
  if (room.startsWith('F') && room.length <= 3) return 'F';
  if (room.startsWith('S') && room.length <= 3) return 'S';
  if (room.startsWith('T')) return 'T';

  // Staircase nodes
  if (room.contains('Staircase')) return 'STAIR';

  // Named rooms
  const fBlockRooms = {
    'Restroom', 'Museum', 'Lab IV', 'Lab V', 'Lab VI', 'Lab VII',
    'Lab VIII', 'UPS', 'Lab III', 'Lab II', 'PG History Dept',
    'Maths Lab', 'Commerce Dept (Aided)', 'Tamil Dept',
    'Maths Dept', 'PG Research Lab', 'Physics Lab', 'Physics Dept',
  };
  if (fBlockRooms.contains(room)) return 'F';

  const sBlockRooms = {
    'CS Lab', 'Zoology Lab', 'Zoology Dept', 'Image Processing Lab',
    'Seminar Hall', 'Library', 'Botany Dept',
    'Dept of Commerce',
  };
  if (sBlockRooms.contains(room)) return 'S';

  const tBlockRooms = {
    'PG Maths Dept', 'Maths Research Lab', 'Maths Library',
    'Maths Faculty Room',
  };
  if (tBlockRooms.contains(room)) return 'T';

  return 'S'; // default
}

/// Returns true if the room is a staircase node.
bool isStaircase(String room) {
  return room.contains('Staircase');
}

/// Room category — used for icon selection.
String roomCategory(String room) {
  if (isStaircase(room)) return 'staircase';
  if (room.contains('Lab') || room.contains('lab')) return 'lab';
  if (room.contains('Dept') || room.contains('Department')) return 'dept';
  if (room.contains('Library') || room.contains('Seminar') || room.contains('Museum')) return 'facility';
  if (room == 'Restroom' || room == 'UPS') return 'utility';
  return 'classroom';
}

/// Virtual canvas size.
const double canvasWidth = 4200;
const double canvasHeight = 2100;
