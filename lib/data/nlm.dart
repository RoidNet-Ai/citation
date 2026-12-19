/// NLM Title Abbreviations for the journals this app knows, keyed by the
/// name as a student types it, put through [nlmKey].
///
/// The abbreviations are the NLM Catalog's own, taken from the list of
/// journals in MEDLINE (ftp.ncbi.nlm.nih.gov/pubmed/J_Medline.txt, retrieved
/// 20 December 2026). Every row names the NLM record it came from, with that
/// record's NlmId, in docs/nlm-abbreviations.md, so any line here can be
/// checked against the source in one lookup.
///
/// A journal that is not on this list is printed as the student typed it.
/// A guessed abbreviation is a wrong reference the reader cannot spot, and
/// the app does not guess.
const Map<String, String> nlmAbbreviations = {
  'academic medicine': 'Acad Med', // 8904605
  'advances in health sciences education': 'Adv Health Sci Educ Theory Pract', // 9612021
  'american educational research journal': 'Am Educ Res J', // 9879361
  'american journal of health system pharmacy': 'Am J Health Syst Pharm', // 9503023
  'american journal of nursing': 'Am J Nurs', // 0372646
  'american journal of pharmaceutical education': 'Am J Pharm Educ', // 0372650
  'american journal of psychiatry': 'Am J Psychiatry', // 0370512
  'american journal of public health': 'Am J Public Health', // 1254074
  'american journal of speech language pathology': 'Am J Speech Lang Pathol', // 9114726
  'anatomical sciences education': 'Anat Sci Educ', // 101392205
  'annals of internal medicine': 'Ann Intern Med', // 0372351
  'applied linguistics': 'Appl Linguist', // 101676788
  'archives of disease in childhood': 'Arch Dis Child', // 0372434
  'assessment and evaluation in higher education': 'Assess Eval High Educ', // 101654153
  'autism': 'Autism', // 9713494
  'behaviour research and therapy': 'Behav Res Ther', // 0372477
  'bmc medical education': 'BMC Med Educ', // 101088679
  'bmc medicine': 'BMC Med', // 101190723
  'bmc nursing': 'BMC Nurs', // 101088683
  'bmc public health': 'BMC Public Health', // 100968562
  'bmj': 'BMJ', // 8900488
  'british educational research journal': 'Br Educ Res J', // 9885133
  'british journal of educational psychology': 'Br J Educ Psychol', // 0370636
  'british journal of psychiatry': 'Br J Psychiatry', // 0342367
  'cell': 'Cell', // 0413066
  'child abuse and neglect': 'Child Abuse Negl', // 7801702
  'child development': 'Child Dev', // 0372725
  'clinical psychology review': 'Clin Psychol Rev', // 8111117
  'clinical simulation in nursing': 'Clin Simul Nurs', // 101486408
  'cochrane database of systematic reviews': 'Cochrane Database Syst Rev', // 100909747
  'cognitive psychology': 'Cogn Psychol', // 0241111
  'cognitive therapy and research': 'Cognit Ther Res', // 7707273
  'computers and education': 'Comput Educ', // 101511025
  'contemporary educational psychology': 'Contemp Educ Psychol', // 7605280
  'depression and anxiety': 'Depress Anxiety', // 9708816
  'developmental psychology': 'Dev Psychol', // 0260564
  'dyslexia': 'Dyslexia', // 9511375
  'educational and psychological measurement': 'Educ Psychol Meas', // 0372767
  'educational psychologist': 'Educ Psychol', // 0412727
  'educational researcher': 'Educ Res', // 100971889
  'educational review': 'Educ Rev (Birm)', // 101771244
  'frontiers in psychology': 'Front Psychol', // 101550902
  'health education and behavior': 'Health Educ Behav', // 9704962
  'health education research': 'Health Educ Res', // 8608459
  'higher education': 'High Educ (Dordr)', // 101726121
  'ieee transactions on education': 'IEEE Trans Ed', // 101213164
  'international journal of educational research': 'Int J Educ Res', // 101512086
  'international journal of epidemiology': 'Int J Epidemiol', // 7802871
  'international journal of nursing practice': 'Int J Nurs Pract', // 9613615
  'international journal of nursing studies': 'Int J Nurs Stud', // 0400675
  'international journal of speech language pathology': 'Int J Speech Lang Pathol', // 101320232
  'international journal of stem education': 'Int J STEM Educ', // 101738908
  'jama': 'JAMA', // 7501160
  'jama pediatrics': 'JAMA Pediatr', // 101589544
  'jama psychiatry': 'JAMA Psychiatry', // 101589550
  'journal of adolescent health': 'J Adolesc Health', // 9102136
  'journal of advanced nursing': 'J Adv Nurs', // 7609811
  'journal of affective disorders': 'J Affect Disord', // 7906073
  'journal of anxiety disorders': 'J Anxiety Disord', // 8710131
  'journal of applied psychology': 'J Appl Psychol', // 0222526
  'journal of autism and developmental disorders': 'J Autism Dev Disord', // 7904301
  'journal of child psychology and psychiatry': 'J Child Psychol Psychiatry', // 0375361
  'journal of clinical epidemiology': 'J Clin Epidemiol', // 8801383
  'journal of clinical nursing': 'J Clin Nurs', // 9207302
  'journal of consulting and clinical psychology': 'J Consult Clin Psychol', // 0136553
  'journal of curriculum studies': 'J Curric Stud', // 9918769585606676
  'journal of dental education': 'J Dent Educ', // 8000150
  'journal of educational measurement': 'J Educ Meas', // 9886967
  'journal of educational psychology': 'J Educ Psychol', // 0135751
  'journal of engineering education': 'J Eng Edu', // 9918680585006676
  'journal of epidemiology and community health': 'J Epidemiol Community Health', // 7909766
  'journal of experimental psychology general': 'J Exp Psychol Gen', // 7502587
  'journal of graduate medical education': 'J Grad Med Educ', // 101521733
  'journal of learning disabilities': 'J Learn Disabil', // 0157312
  'journal of literacy research': 'J Lit Res', // 101514034
  'journal of nursing education': 'J Nurs Educ', // 7705432
  'journal of nursing management': 'J Nurs Manag', // 9306050
  'journal of nursing scholarship': 'J Nurs Scholarsh', // 100911591
  'journal of orthopaedic and sports physical therapy': 'J Orthop Sports Phys Ther', // 7908150
  'journal of personality and social psychology': 'J Pers Soc Psychol', // 0014171
  'journal of professional nursing': 'J Prof Nurs', // 8511298
  'journal of research in science teaching': 'J Res Sci Teach', // 101665844
  'journal of school nursing': 'J Sch Nurs', // 9206498
  'journal of school psychology': 'J Sch Psychol', // 0050303
  'journal of second language writing': 'J Second Lang Writ', // 101705389
  'journal of speech language and hearing research': 'J Speech Lang Hear Res', // 9705610
  'journal of the american dental association': 'J Am Dent Assoc', // 7503060
  'lancet': 'Lancet', // 2985213R
  'lancet public health': 'Lancet Public Health', // 101699003
  'language learning': 'Lang Learn', // 0216665
  'language speech and hearing services in schools': 'Lang Speech Hear Serv Sch', // 0323431
  'learning and instruction': 'Learn Instr', // 9885888
  'learning disability quarterly': 'Learn Disabil Q', // 8800180
  'medical education': 'Med Educ', // 7605655
  'medical teacher': 'Med Teach', // 7909593
  'memory and cognition': 'Mem Cognit', // 0357443
  'nature': 'Nature', // 0410462
  'new england journal of medicine': 'N Engl J Med', // 0255562
  'nurse education in practice': 'Nurse Educ Pract', // 101090848
  'nurse education today': 'Nurse Educ Today', // 8511379
  'nursing ethics': 'Nurs Ethics', // 9433357
  'nursing standard': 'Nurs Stand', // 9012906
  'oxford review of education': 'Oxf Rev Educ', // 101677315
  'pediatrics': 'Pediatrics', // 0376422
  'perspectives on medical education': 'Perspect Med Educ', // 101590643
  'physical therapy': 'Phys Ther', // 0022623
  'plos medicine': 'PLoS Med', // 101231360
  'plos one': 'PLoS One', // 101285081
  'preventive medicine': 'Prev Med', // 0322116
  'psychological bulletin': 'Psychol Bull', // 0376473
  'psychological review': 'Psychol Rev', // 0376476
  'psychotherapy and psychosomatics': 'Psychother Psychosom', // 0024046
  'public health nursing': 'Public Health Nurs', // 8501498
  'reading research quarterly': 'Read Res Q', // 9881215
  'research in nursing and health': 'Res Nurs Health', // 7806136
  'review of educational research': 'Rev Educ Res', // 20130240R
  'school psychology review': 'School Psych Rev', // 9887369
  'science': 'Science', // 0404511
  'science education': 'Sci Educ', // 0325627
  'social science and medicine': 'Soc Sci Med (1967)', // 0121744
  'studies in higher education': 'Stud High Educ', // 9918471488906676
  'studies in second language acquisition': 'Stud Second Lang Acquis', // 101638582
  'teaching and learning in medicine': 'Teach Learn Med', // 8910884
  'worldviews on evidence based nursing': 'Worldviews Evid Based Nurs', // 101185267
};

/// The key a journal name is looked up by: lower case, no leading "the",
/// "&" read as "and", and every other run of punctuation turned into one
/// space. So "The Journal of Advanced Nursing", "journal of advanced
/// nursing." and "Computers & Education" find their rows.
String nlmKey(String raw) {
  var t = raw.toLowerCase().trim();
  t = t.replaceFirst(RegExp(r'^the\s+'), '');
  t = t.replaceAll('&', 'and');
  t = t.replaceAll(RegExp(r'[^a-z0-9]+'), ' ');
  return t.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// The NLM abbreviation for [journal], or null when the journal is not one
/// this app has verified.
String? nlmAbbreviation(String journal) =>
    nlmAbbreviations[nlmKey(journal)];
