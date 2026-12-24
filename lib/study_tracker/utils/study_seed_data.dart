import '../models/study_models.dart';

class StudySeedData {
  static List<ExamProfile> createDefaultPresets() {
    final nextYear = DateTime.now().year + 1;
    return [
      // 1. JEE Mains Preset
      ExamProfile(
        id: 'preset-jee-mains',
        name: 'JEE Mains $nextYear',
        category: ExamCategory.engineering,
        presetKey: 'jee_mains',
        presetVersion: 1,
        examDate: '$nextYear-04-10',
        maxScore: 300,
        targetScore: 220,
        dailyGoalMinutes: 360,
        subjects: [
          SubjectNode(
            id: 'jee-phys',
            examId: 'preset-jee-mains',
            name: 'Physics',
            chapters: [
              ChapterNode(
                id: 'phys-mech',
                subjectId: 'jee-phys',
                name: 'Kinematics & Mechanics',
                topics: [
                  TopicNode(
                    id: 'top-kinematics',
                    chapterId: 'phys-mech',
                    name: 'Motion in 1D & 2D',
                    subtopics: [
                      SubtopicNode(id: 'st-proj-motion', topicId: 'top-kinematics', name: 'Projectile Motion'),
                      SubtopicNode(id: 'st-rel-vel', topicId: 'top-kinematics', name: 'Relative Velocity'),
                    ],
                  ),
                  TopicNode(
                    id: 'top-laws-motion',
                    chapterId: 'phys-mech',
                    name: 'Newton\'s Laws & Friction',
                    subtopics: [
                      SubtopicNode(id: 'st-free-body', topicId: 'top-laws-motion', name: 'Free Body Diagrams'),
                      SubtopicNode(id: 'st-friction-blocks', topicId: 'top-laws-motion', name: 'Block on Block Friction'),
                    ],
                  ),
                ],
              ),
              ChapterNode(
                id: 'phys-electro',
                subjectId: 'jee-phys',
                name: 'Electrostatics & Current',
                topics: [
                  TopicNode(
                    id: 'top-coulomb',
                    chapterId: 'phys-electro',
                    name: 'Coulomb\'s Law & Field',
                    subtopics: [
                      SubtopicNode(id: 'st-electric-flux', topicId: 'top-coulomb', name: 'Gauss Law & Flux'),
                      SubtopicNode(id: 'st-capacitors', topicId: 'top-coulomb', name: 'Capacitance & Dielectrics'),
                    ],
                  ),
                ],
              ),
            ],
          ),
          SubjectNode(
            id: 'jee-chem',
            examId: 'preset-jee-mains',
            name: 'Chemistry',
            chapters: [
              ChapterNode(
                id: 'chem-org',
                subjectId: 'jee-chem',
                name: 'Organic Chemistry GOC',
                topics: [
                  TopicNode(
                    id: 'top-goc',
                    chapterId: 'chem-org',
                    name: 'IUPAC & Isomerism',
                    subtopics: [
                      SubtopicNode(id: 'st-resonance', topicId: 'top-goc', name: 'Resonance & Hyperconjugation'),
                      SubtopicNode(id: 'st-optical-iso', topicId: 'top-goc', name: 'Optical Isomerism'),
                    ],
                  ),
                ],
              ),
            ],
          ),
          SubjectNode(
            id: 'jee-maths',
            examId: 'preset-jee-mains',
            name: 'Mathematics',
            chapters: [
              ChapterNode(
                id: 'maths-calc',
                subjectId: 'jee-maths',
                name: 'Calculus',
                topics: [
                  TopicNode(
                    id: 'top-limits',
                    chapterId: 'maths-calc',
                    name: 'Limits, Continuity & Differentiability',
                    subtopics: [
                      SubtopicNode(id: 'st-lhospital', topicId: 'top-limits', name: 'L\'Hopital Rule & Expansion'),
                      SubtopicNode(id: 'st-def-integral', topicId: 'top-limits', name: 'Definite Integration Properties'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // 2. NEET UG Preset
      ExamProfile(
        id: 'preset-neet-ug',
        name: 'NEET UG 2025',
        category: ExamCategory.medical,
        presetKey: 'neet_ug',
        presetVersion: 1,
        examDate: '2025-05-04',
        maxScore: 720,
        targetScore: 650,
        dailyGoalMinutes: 420,
        subjects: [
          SubjectNode(
            id: 'neet-bio',
            examId: 'preset-neet-ug',
            name: 'Biology (Botany & Zoology)',
            chapters: [
              ChapterNode(
                id: 'bio-genetics',
                subjectId: 'neet-bio',
                name: 'Genetics & Evolution',
                topics: [
                  TopicNode(
                    id: 'top-mendel',
                    chapterId: 'bio-genetics',
                    name: 'Mendelian Genetics',
                    subtopics: [
                      SubtopicNode(id: 'st-monohybrid', topicId: 'top-mendel', name: 'Monohybrid & Dihybrid Cross'),
                      SubtopicNode(id: 'st-dna-replication', topicId: 'top-mendel', name: 'DNA Structure & Replication'),
                    ],
                  ),
                ],
              ),
            ],
          ),
          SubjectNode(
            id: 'neet-chem',
            examId: 'preset-neet-ug',
            name: 'Chemistry',
            chapters: [
              ChapterNode(
                id: 'neet-chem-inorg',
                subjectId: 'neet-chem',
                name: 'Inorganic Chemistry NCERT',
                topics: [
                  TopicNode(
                    id: 'top-pblock',
                    chapterId: 'neet-chem-inorg',
                    name: 'p-Block Elements',
                    subtopics: [
                      SubtopicNode(id: 'st-group15', topicId: 'top-pblock', name: 'Group 15 Nitrogen Family'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // 3. SSC CGL Preset
      ExamProfile(
        id: 'preset-ssc-cgl',
        name: 'SSC CGL Tier-1',
        category: ExamCategory.ssc,
        presetKey: 'ssc_cgl',
        presetVersion: 1,
        examDate: '2025-09-20',
        maxScore: 200,
        targetScore: 155,
        dailyGoalMinutes: 300,
        subjects: [
          SubjectNode(
            id: 'ssc-quant',
            examId: 'preset-ssc-cgl',
            name: 'Quantitative Aptitude',
            chapters: [
              ChapterNode(
                id: 'quant-arith',
                subjectId: 'ssc-quant',
                name: 'Arithmetic Maths',
                topics: [
                  TopicNode(
                    id: 'top-percentage',
                    chapterId: 'quant-arith',
                    name: 'Percentage & Profit Loss',
                    subtopics: [
                      SubtopicNode(id: 'st-discount-mrp', topicId: 'top-percentage', name: 'Marked Price & Successive Discount'),
                    ],
                  ),
                ],
              ),
            ],
          ),
          SubjectNode(
            id: 'ssc-reasoning',
            examId: 'preset-ssc-cgl',
            name: 'Reasoning Ability',
            chapters: [
              ChapterNode(
                id: 'reas-verbal',
                subjectId: 'ssc-reasoning',
                name: 'Verbal Reasoning',
                topics: [
                  TopicNode(
                    id: 'top-coding',
                    chapterId: 'reas-verbal',
                    name: 'Coding Decoding',
                    subtopics: [
                      SubtopicNode(id: 'st-letter-series', topicId: 'top-coding', name: 'Letter Position Shift'),
                    ],
                  ),
                ],
              ),
            ],
          ),
          SubjectNode(
            id: 'ssc-ga',
            examId: 'preset-ssc-cgl',
            name: 'General Awareness',
            chapters: [
              ChapterNode(
                id: 'ga-polity',
                subjectId: 'ssc-ga',
                name: 'Indian Polity & Constitution',
                topics: [
                  TopicNode(
                    id: 'top-articles',
                    chapterId: 'ga-polity',
                    name: 'Fundamental Rights & Articles',
                    subtopics: [
                      SubtopicNode(id: 'st-art-14-32', topicId: 'top-articles', name: 'Articles 14 to 32 Writs'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ];
  }
}
