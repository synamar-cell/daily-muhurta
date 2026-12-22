// [en, te] - complete tables
const tithiNames = [
  ['Shukla Pratipada', 'శుక్ల పాడ్యమి'],
  ['Shukla Dwitiya', 'శుక్ల విదియ'],
  ['Shukla Tritiya', 'శుక్ల తదియ'],
  ['Shukla Chaturthi', 'శుక్ల చవితి'],
  ['Shukla Panchami', 'శుక్ల పంచమి'],
  ['Shukla Shashthi', 'శుక్ల షష్ఠి'],
  ['Shukla Saptami', 'శుక్ల సప్తమి'],
  ['Shukla Ashtami', 'శుక్ల అష్టమి'],
  ['Shukla Navami', 'శుక్ల నవమి'],
  ['Shukla Dashami', 'శుక్ల దశమి'],
  ['Shukla Ekadashi', 'శుక్ల ఏకాదశి'],
  ['Shukla Dwadashi', 'శుక్ల ద్వాదశి'],
  ['Shukla Trayodashi', 'శుక్ల త్రయోదశి'],
  ['Shukla Chaturdashi', 'శుక్ల చతుర్దశి'],
  ['Purnima', 'పౌర్ణమి'],
  ['Krishna Pratipada', 'కృష్ణ పాడ్యమి'],
  ['Krishna Dwitiya', 'కృష్ణ విదియ'],
  ['Krishna Tritiya', 'కృష్ణ తదియ'],
  ['Krishna Chaturthi', 'కృష్ణ చవితి'],
  ['Krishna Panchami', 'కృష్ణ పంచమి'],
  ['Krishna Shashthi', 'కృష్ణ షష్ఠి'],
  ['Krishna Saptami', 'కృష్ణ సప్తమి'],
  ['Krishna Ashtami', 'కృష్ణ అష్టమి'],
  ['Krishna Navami', 'కృష్ణ నవమి'],
  ['Krishna Dashami', 'కృష్ణ దశమి'],
  ['Krishna Ekadashi', 'కృష్ణ ఏకాదశి'],
  ['Krishna Dwadashi', 'కృష్ణ ద్వాదశి'],
  ['Krishna Trayodashi', 'కృష్ణ త్రయోదశి'],
  ['Krishna Chaturdashi', 'కృష్ణ చతుర్దశి'],
  ['Amavasya', 'అమావాస్య'],
];
const nakshatraNames = [
  ['Ashwini', 'అశ్విని'],
  ['Bharani', 'భరణి'],
  ['Krittika', 'కృత్తిక'],
  ['Rohini', 'రోహిణి'],
  ['Mrigashira', 'మృగశిర'],
  ['Ardra', 'ఆరుద్ర'],
  ['Punarvasu', 'పునర్వసు'],
  ['Pushya', 'పుష్యమి'],
  ['Ashlesha', 'ఆశ్లేష'],
  ['Magha', 'మఖ'],
  ['Purva Phalguni', 'పుబ్బ'],
  ['Uttara Phalguni', 'ఉత్తర'],
  ['Hasta', 'హస్త'],
  ['Chitra', 'చిత్త'],
  ['Swati', 'స్వాతి'],
  ['Vishakha', 'విశాఖ'],
  ['Anuradha', 'అనూరాధ'],
  ['Jyeshtha', 'జ్యేష్ఠ'],
  ['Mula', 'మూల'],
  ['Purva Ashadha', 'పూర్వాషాఢ'],
  ['Uttara Ashadha', 'ఉత్తరాషాఢ'],
  ['Shravana', 'శ్రవణం'],
  ['Dhanishta', 'ధనిష్ఠ'],
  ['Shatabhisha', 'శతభిషం'],
  ['Purva Bhadrapada', 'పూర్వాభాద్ర'],
  ['Uttara Bhadrapada', 'ఉత్తరాభాద్ర'],
  ['Revati', 'రేవతి'],
];
const yogaNames = [
  ['Vishkambha', 'విష్కంభం'],
  ['Priti', 'ప్రీతి'],
  ['Ayushman', 'ఆయుష్మాన్'],
  ['Saubhagya', 'సౌభాగ్యం'],
  ['Shobhana', 'శోభనం'],
  ['Atiganda', 'అతిగండం'],
  ['Sukarman', 'సుకర్మ'],
  ['Dhriti', 'ధృతి'],
  ['Shula', 'శూలం'],
  ['Ganda', 'గండం'],
  ['Vriddhi', 'వృద్ధి'],
  ['Dhruva', 'ధ్రువం'],
  ['Vyaghata', 'వ్యాఘాతం'],
  ['Harshana', 'హర్షణం'],
  ['Vajra', 'వజ్రం'],
  ['Siddhi', 'సిద్ధి'],
  ['Vyatipata', 'వ్యతీపాతం'],
  ['Variyan', 'వరీయాన్'],
  ['Parigha', 'పరిఘం'],
  ['Shiva', 'శివం'],
  ['Siddha', 'సిద్ధం'],
  ['Sadhya', 'సాధ్యం'],
  ['Shubha', 'శుభం'],
  ['Shukla', 'శుక్లం'],
  ['Brahma', 'బ్రహ్మం'],
  ['Indra', 'ఇంద్రం'],
  ['Vaidhriti', 'వైధృతి'],
];
// 60 half-tithis: 0 Kimstughna, 1-56 repeating 7 (8 cycles), 57 Shakuni,58 Chatushpada,59 Naga
final karanaSequence = (() {
  const rep = [
    ['Bava', 'బవ'],
    ['Balava', 'బాలవ'],
    ['Kaulava', 'కౌలవ'],
    ['Taitila', 'తైతిల'],
    ['Gara', 'గరజి'],
    ['Vanija', 'వణిజ'],
    ['Vishti', 'విష్టి'],
  ];
  return <List<String>>[
    ['Kimstughna', 'కింస్తుఘ్నం'],
    for (var i = 0; i < 56; i++) rep[i % 7],
    ['Shakuni', 'శకుని'],
    ['Chatushpada', 'చతుష్పాదం'],
    ['Naga', 'నాగం'],
  ];
})();
const varaNames = [
  ['Sunday', 'ఆదివారం'],
  ['Monday', 'సోమవారం'],
  ['Tuesday', 'మంగళవారం'],
  ['Wednesday', 'బుధవారం'],
  ['Thursday', 'గురువారం'],
  ['Friday', 'శుక్రవారం'],
  ['Saturday', 'శనివారం'],
];
const masaNames = [
  ['Chaitra', 'చైత్రం'],
  ['Vaishakha', 'వైశాఖం'],
  ['Jyeshtha', 'జ్యేష్ఠం'],
  ['Ashadha', 'ఆషాఢం'],
  ['Shravana', 'శ్రావణం'],
  ['Bhadrapada', 'భాద్రపదం'],
  ['Ashvina', 'ఆశ్వయుజం'],
  ['Kartika', 'కార్తీకం'],
  ['Margashira', 'మార్గశిరం'],
  ['Pushya', 'పుష్యం'],
  ['Magha', 'మాఘం'],
  ['Phalguna', 'ఫాల్గుణం'],
];
// Ritu by Amanta month pair: Chaitra-Vaishakha, Jyeshtha-Ashadha,
// Shravana-Bhadrapada, Ashvina-Kartika, Margashira-Pushya, Magha-Phalguna.
const rituNames = [
  ['Vasanta', 'వసంత'],
  ['Grishma', 'గ్రీష్మ'],
  ['Varsha', 'వర్ష'],
  ['Sharad', 'శరద్'],
  ['Hemanta', 'హేమంత'],
  ['Shishira', 'శిశిర ఋతువు'],
];
// Sidereal ayana: Makara-Mithuna Uttarayana, Karka-Dhanu Dakshinayana.
const ayanaNames = [
  ['Uttarayana', 'ఉత్తరాయణం'],
  ['Dakshinayana', 'దక్షిణాయనం'],
];
const adhikaPrefix = ['Adhika', 'అధిక'];
const kshayaPrefix = ['Kshaya', 'క్షయ'];

// Amrit Kalam / Varjyam starting ghatis by nakshatra (index into
// nakshatraNames). Each nakshatra is reckoned as 60 ghatis scaled to
// its real duration; each window is 4 ghatis long. Traditional lookup
// table (Amrita/Tyajya ghati tables as printed in Prashnamarga and
// almanacs; Anuradha Amrit 34 is the almanac value, Ardra/Hasta/Mula
// Varjyam are almanac values, and Mula has two Varjyam windows).
const amritVarjyamGhatis = <({int amrit, List<int> varjyam})>[
  (amrit: 42, varjyam: [50]), // Ashwini
  (amrit: 48, varjyam: [24]), // Bharani
  (amrit: 54, varjyam: [30]), // Krittika
  (amrit: 52, varjyam: [40]), // Rohini
  (amrit: 38, varjyam: [14]), // Mrigashira
  (amrit: 35, varjyam: [21]), // Ardra
  (amrit: 54, varjyam: [30]), // Punarvasu
  (amrit: 44, varjyam: [20]), // Pushya
  (amrit: 56, varjyam: [32]), // Ashlesha
  (amrit: 54, varjyam: [30]), // Magha
  (amrit: 44, varjyam: [20]), // Purva Phalguni
  (amrit: 42, varjyam: [18]), // Uttara Phalguni
  (amrit: 45, varjyam: [21]), // Hasta
  (amrit: 44, varjyam: [20]), // Chitra
  (amrit: 38, varjyam: [14]), // Swati
  (amrit: 38, varjyam: [14]), // Vishakha
  (amrit: 34, varjyam: [10]), // Anuradha
  (amrit: 38, varjyam: [14]), // Jyeshtha
  (amrit: 44, varjyam: [20, 56]), // Mula: two Varjyam windows
  (amrit: 48, varjyam: [24]), // Purva Ashadha
  (amrit: 44, varjyam: [20]), // Uttara Ashadha
  (amrit: 34, varjyam: [10]), // Shravana
  (amrit: 34, varjyam: [10]), // Dhanishta
  (amrit: 42, varjyam: [18]), // Shatabhisha
  (amrit: 40, varjyam: [16]), // Purva Bhadrapada
  (amrit: 48, varjyam: [24]), // Uttara Bhadrapada
  (amrit: 54, varjyam: [30]), // Revati
];

// Durmuhurta parts by weekday of the Hindu day (Dart weekday:
// Monday = 1 ... Sunday = 7). Day muhurta is daylight/15 from sunrise;
// night muhurta is night/15 from sunset. Parts are 1-indexed.
const durmuhurtaParts = <int, List<({bool night, int part})>>{
  DateTime.sunday: [(night: false, part: 14)],
  DateTime.monday: [(night: false, part: 9), (night: false, part: 12)],
  DateTime.tuesday: [(night: false, part: 4), (night: true, part: 7)],
  DateTime.wednesday: [(night: false, part: 8)],
  DateTime.thursday: [(night: false, part: 6), (night: false, part: 12)],
  DateTime.friday: [(night: false, part: 4), (night: false, part: 9)],
  DateTime.saturday: [(night: false, part: 1), (night: false, part: 2)],
};
