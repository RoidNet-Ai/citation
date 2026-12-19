# Journal abbreviations, and where each one comes from

AMA and Vancouver abbreviate the journal name. The app prints an
abbreviation only when it has the NLM Catalog's own, and prints the name as
typed for every other journal, because a guessed abbreviation is a wrong
reference the reader cannot spot.

Source: the NLM Catalog list of journals in MEDLINE,
`ftp.ncbi.nlm.nih.gov/pubmed/J_Medline.txt`, retrieved 20 December 2026.
Each row gives the name as a student types it, the abbreviation the app
prints, the NLM record it was read from, and that record's NlmId, so a line
in `lib/data/nlm.dart` can be checked against the source in one lookup.

| Typed | Prints | NLM record | NlmId |
| --- | --- | --- | --- |
| Academic Medicine | Acad Med | Academic medicine : journal of the Association of American Medical Colleges | 8904605 |
| Advances in Health Sciences Education | Adv Health Sci Educ Theory Pract | Advances in health sciences education : theory and practice | 9612021 |
| American Educational Research Journal | Am Educ Res J | American educational research journal | 9879361 |
| American Journal of Health-System Pharmacy | Am J Health Syst Pharm | American journal of health-system pharmacy : AJHP : official journal of the American Society of Health-System Pharmacists | 9503023 |
| American Journal of Nursing | Am J Nurs | The American journal of nursing | 0372646 |
| American Journal of Pharmaceutical Education | Am J Pharm Educ | American journal of pharmaceutical education | 0372650 |
| American Journal of Psychiatry | Am J Psychiatry | The American journal of psychiatry | 0370512 |
| American Journal of Public Health | Am J Public Health | American journal of public health | 1254074 |
| American Journal of Speech-Language Pathology | Am J Speech Lang Pathol | American journal of speech-language pathology | 9114726 |
| Anatomical Sciences Education | Anat Sci Educ | Anatomical sciences education | 101392205 |
| Annals of Internal Medicine | Ann Intern Med | Annals of internal medicine | 0372351 |
| Applied Linguistics | Appl Linguist | Applied linguistics | 101676788 |
| Archives of Disease in Childhood | Arch Dis Child | Archives of disease in childhood | 0372434 |
| Assessment & Evaluation in Higher Education | Assess Eval High Educ | Assessment and evaluation in higher education | 101654153 |
| Autism | Autism | Autism : the international journal of research and practice | 9713494 |
| Behaviour Research and Therapy | Behav Res Ther | Behaviour research and therapy | 0372477 |
| BMC Medical Education | BMC Med Educ | BMC medical education | 101088679 |
| BMC Medicine | BMC Med | BMC medicine | 101190723 |
| BMC Nursing | BMC Nurs | BMC nursing | 101088683 |
| BMC Public Health | BMC Public Health | BMC public health | 100968562 |
| BMJ | BMJ | BMJ (Clinical research ed.) | 8900488 |
| British Educational Research Journal | Br Educ Res J | British educational research journal | 9885133 |
| British Journal of Educational Psychology | Br J Educ Psychol | The British journal of educational psychology | 0370636 |
| British Journal of Psychiatry | Br J Psychiatry | The British journal of psychiatry : the journal of mental science | 0342367 |
| Cell | Cell | Cell | 0413066 |
| Child Abuse & Neglect | Child Abuse Negl | Child abuse & neglect | 7801702 |
| Child Development | Child Dev | Child development | 0372725 |
| Clinical Psychology Review | Clin Psychol Rev | Clinical psychology review | 8111117 |
| Clinical Simulation in Nursing | Clin Simul Nurs | Clinical simulation in nursing | 101486408 |
| Cochrane Database of Systematic Reviews | Cochrane Database Syst Rev | The Cochrane database of systematic reviews | 100909747 |
| Cognitive Psychology | Cogn Psychol | Cognitive psychology | 0241111 |
| Cognitive Therapy and Research | Cognit Ther Res | Cognitive therapy and research | 7707273 |
| Computers & Education | Comput Educ | Computers & education | 101511025 |
| Contemporary Educational Psychology | Contemp Educ Psychol | Contemporary educational psychology | 7605280 |
| Depression and Anxiety | Depress Anxiety | Depression and anxiety | 9708816 |
| Developmental Psychology | Dev Psychol | Developmental psychology | 0260564 |
| Dyslexia | Dyslexia | Dyslexia (Chichester, England) | 9511375 |
| Educational and Psychological Measurement | Educ Psychol Meas | Educational and psychological measurement | 0372767 |
| Educational Psychologist | Educ Psychol | Educational psychologist | 0412727 |
| Educational Researcher | Educ Res | Educational researcher (Washington, D.C. : 1972) | 100971889 |
| Educational Review | Educ Rev (Birm) | Educational review | 101771244 |
| Frontiers in Psychology | Front Psychol | Frontiers in psychology | 101550902 |
| Health Education & Behavior | Health Educ Behav | Health education & behavior : the official publication of the Society for Public Health Education | 9704962 |
| Health Education Research | Health Educ Res | Health education research | 8608459 |
| Higher Education | High Educ (Dordr) | Higher education | 101726121 |
| IEEE Transactions on Education | IEEE Trans Ed | IEEE transactions on education | 101213164 |
| International Journal of Educational Research | Int J Educ Res | International journal of educational research | 101512086 |
| International Journal of Epidemiology | Int J Epidemiol | International journal of epidemiology | 7802871 |
| International Journal of Nursing Practice | Int J Nurs Pract | International journal of nursing practice | 9613615 |
| International Journal of Nursing Studies | Int J Nurs Stud | International journal of nursing studies | 0400675 |
| International Journal of Speech-Language Pathology | Int J Speech Lang Pathol | International journal of speech-language pathology | 101320232 |
| International Journal of STEM Education | Int J STEM Educ | International journal of STEM education | 101738908 |
| JAMA | JAMA | JAMA | 7501160 |
| JAMA Pediatrics | JAMA Pediatr | JAMA pediatrics | 101589544 |
| JAMA Psychiatry | JAMA Psychiatry | JAMA psychiatry | 101589550 |
| Journal of Adolescent Health | J Adolesc Health | The Journal of adolescent health : official publication of the Society for Adolescent Medicine | 9102136 |
| Journal of Advanced Nursing | J Adv Nurs | Journal of advanced nursing | 7609811 |
| Journal of Affective Disorders | J Affect Disord | Journal of affective disorders | 7906073 |
| Journal of Anxiety Disorders | J Anxiety Disord | Journal of anxiety disorders | 8710131 |
| Journal of Applied Psychology | J Appl Psychol | The Journal of applied psychology | 0222526 |
| Journal of Autism and Developmental Disorders | J Autism Dev Disord | Journal of autism and developmental disorders | 7904301 |
| Journal of Child Psychology and Psychiatry | J Child Psychol Psychiatry | Journal of child psychology and psychiatry, and allied disciplines | 0375361 |
| Journal of Clinical Epidemiology | J Clin Epidemiol | Journal of clinical epidemiology | 8801383 |
| Journal of Clinical Nursing | J Clin Nurs | Journal of clinical nursing | 9207302 |
| Journal of Consulting and Clinical Psychology | J Consult Clin Psychol | Journal of consulting and clinical psychology | 0136553 |
| Journal of Curriculum Studies | J Curric Stud | Journal of curriculum studies : JCS | 9918769585606676 |
| Journal of Dental Education | J Dent Educ | Journal of dental education | 8000150 |
| Journal of Educational Measurement | J Educ Meas | Journal of educational measurement | 9886967 |
| Journal of Educational Psychology | J Educ Psychol | Journal of educational psychology | 0135751 |
| Journal of Engineering Education | J Eng Edu | Journal of engineering education | 9918680585006676 |
| Journal of Epidemiology and Community Health | J Epidemiol Community Health | Journal of epidemiology and community health | 7909766 |
| Journal of Experimental Psychology: General | J Exp Psychol Gen | Journal of experimental psychology. General | 7502587 |
| Journal of Graduate Medical Education | J Grad Med Educ | Journal of graduate medical education | 101521733 |
| Journal of Learning Disabilities | J Learn Disabil | Journal of learning disabilities | 0157312 |
| Journal of Literacy Research | J Lit Res | Journal of literacy research : JLR | 101514034 |
| Journal of Nursing Education | J Nurs Educ | The Journal of nursing education | 7705432 |
| Journal of Nursing Management | J Nurs Manag | Journal of nursing management | 9306050 |
| Journal of Nursing Scholarship | J Nurs Scholarsh | Journal of nursing scholarship : an official publication of Sigma Theta Tau International Honor Society of Nursing | 100911591 |
| Journal of Orthopaedic & Sports Physical Therapy | J Orthop Sports Phys Ther | The Journal of orthopaedic and sports physical therapy | 7908150 |
| Journal of Personality and Social Psychology | J Pers Soc Psychol | Journal of personality and social psychology | 0014171 |
| Journal of Professional Nursing | J Prof Nurs | Journal of professional nursing : official journal of the American Association of Colleges of Nursing | 8511298 |
| Journal of Research in Science Teaching | J Res Sci Teach | Journal of research in science teaching | 101665844 |
| Journal of School Nursing | J Sch Nurs | The Journal of school nursing : the official publication of the National Association of School Nurses | 9206498 |
| Journal of School Psychology | J Sch Psychol | Journal of school psychology | 0050303 |
| Journal of Second Language Writing | J Second Lang Writ | Journal of second language writing | 101705389 |
| Journal of Speech, Language, and Hearing Research | J Speech Lang Hear Res | Journal of speech, language, and hearing research : JSLHR | 9705610 |
| Journal of the American Dental Association | J Am Dent Assoc | Journal of the American Dental Association (1939) | 7503060 |
| Lancet | Lancet | Lancet (London, England) | 2985213R |
| Lancet Public Health | Lancet Public Health | The Lancet. Public health | 101699003 |
| Language Learning | Lang Learn | Language learning | 0216665 |
| Language, Speech, and Hearing Services in Schools | Lang Speech Hear Serv Sch | Language, speech, and hearing services in schools | 0323431 |
| Learning and Instruction | Learn Instr | Learning and instruction | 9885888 |
| Learning Disability Quarterly | Learn Disabil Q | Learning disability quarterly : journal of the Division for Children with Learning Disabilities | 8800180 |
| Medical Education | Med Educ | Medical education | 7605655 |
| Medical Teacher | Med Teach | Medical teacher | 7909593 |
| Memory & Cognition | Mem Cognit | Memory & cognition | 0357443 |
| Nature | Nature | Nature | 0410462 |
| New England Journal of Medicine | N Engl J Med | The New England journal of medicine | 0255562 |
| Nurse Education in Practice | Nurse Educ Pract | Nurse education in practice | 101090848 |
| Nurse Education Today | Nurse Educ Today | Nurse education today | 8511379 |
| Nursing Ethics | Nurs Ethics | Nursing ethics | 9433357 |
| Nursing Standard | Nurs Stand | Nursing standard (Royal College of Nursing (Great Britain) : 1987) | 9012906 |
| Oxford Review of Education | Oxf Rev Educ | Oxford review of education | 101677315 |
| Pediatrics | Pediatrics | Pediatrics | 0376422 |
| Perspectives on Medical Education | Perspect Med Educ | Perspectives on medical education | 101590643 |
| Physical Therapy | Phys Ther | Physical therapy | 0022623 |
| PLoS Medicine | PLoS Med | PLoS medicine | 101231360 |
| PLoS ONE | PLoS One | PloS one | 101285081 |
| Preventive Medicine | Prev Med | Preventive medicine | 0322116 |
| Psychological Bulletin | Psychol Bull | Psychological bulletin | 0376473 |
| Psychological Review | Psychol Rev | Psychological review | 0376476 |
| Psychotherapy and Psychosomatics | Psychother Psychosom | Psychotherapy and psychosomatics | 0024046 |
| Public Health Nursing | Public Health Nurs | Public health nursing (Boston, Mass.) | 8501498 |
| Reading Research Quarterly | Read Res Q | Reading research quarterly | 9881215 |
| Research in Nursing & Health | Res Nurs Health | Research in nursing & health | 7806136 |
| Review of Educational Research | Rev Educ Res | Review of educational research | 20130240R |
| School Psychology Review | School Psych Rev | School psychology review | 9887369 |
| Science | Science | Science (New York, N.Y.) | 0404511 |
| Science Education | Sci Educ | Science education | 0325627 |
| Social Science & Medicine | Soc Sci Med | Social science & medicine (1982) | 8303205 |
| Social Science & Medicine | Soc Sci Med | Social science & medicine (1982) | 8303205 |
| Studies in Higher Education | Stud High Educ | Studies in higher education | 9918471488906676 |
| Studies in Second Language Acquisition | Stud Second Lang Acquis | Studies in second language acquisition | 101638582 |
| Teaching and Learning in Medicine | Teach Learn Med | Teaching and learning in medicine | 8910884 |
| Worldviews on Evidence-Based Nursing | Worldviews Evid Based Nurs | Worldviews on evidence-based nursing | 101185267 |
