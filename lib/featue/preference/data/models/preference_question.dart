class PreferenceQuestion {
  final int id;
  final String title;
  final bool isMultiSelect;
  final List<String> options;

  const PreferenceQuestion({
    required this.id,
    required this.title,
    required this.isMultiSelect,
    required this.options,
  });
}

const List<PreferenceQuestion> preferenceQuestions = [
  PreferenceQuestion(
    id: 1,
    title: 'Which areas of your life are highest priority right now?',
    isMultiSelect: true,
    options: [
      'Study & Academics',
      'Career',
      'Personal Development',
      'Health & Wellness',
      'Family & Relationships',
      'Social Life',
      'Hobbies',
    ],
  ),
  PreferenceQuestion(
    id: 2,
    title: 'What helps you understand a difficult topic?',
    isMultiSelect: true,
    options: [
      'Visual Learning',
      'Reading ',
      'Listening ',
      'Practical Learning ',
      'Learning Style ',
    ],
  ),
  PreferenceQuestion(
    id: 3,
    title: 'What is your major?',
    isMultiSelect: false,
    options: [
      'Computer Science',
      'Information Technology',
      'Engineering',
      'Business Administration',
      'Medicine',
      'Pharmacy',
      'Other',
    ],
  ),
  PreferenceQuestion(
    id: 4,
    title: 'When are you most productive?',
    isMultiSelect: false,
    options: [
      'Early Morning',
      'Morning',
      'Afternoon',
      'Evening',
      'Late Night',
    ],
  ),
  PreferenceQuestion(
    id: 5,
    title: 'What types of tasks do you find difficult?',
    isMultiSelect: true,
    options: [
      'Coding',
      'Studying',
      'Writing',
      'Research',
      'Problem Solving',
      'Time Management',
      'Other',
    ],
  ),
  PreferenceQuestion(
    id: 6,
    title: 'When do you feel least productive?',
    isMultiSelect: false,
    options: [
      'Early Morning',
      'Morning',
      'Afternoon',
      'Evening',
      'Late Night',
    ],
  ),
  PreferenceQuestion(
    id: 7,
    title: 'Where should hard tasks (coding, studying, writing) go?',
    isMultiSelect: false,
    options: [
      'Morning',
      'Afternoon',
      'Evening',
      'No Specific Preference',
    ],
  ),
  PreferenceQuestion(
    id: 8,
    title: 'Where should light tasks (email, admin) go?',
    isMultiSelect: false,
    options: [
      'Morning',
      'Afternoon',
      'Evening',
      'No Specific Preference',
    ],
  ),
  PreferenceQuestion(
    id: 9,
    title: 'What is your current education or work level?',
    isMultiSelect: false,
    options: [
      'High School Student',
      'Undergraduate Student',
      'Graduate Student',
      'Full-Time Employee',
      'Part-Time Employee',
      'Freelancer',
      'Other',
    ],
  ),
  PreferenceQuestion(
    id: 10,
    title: 'Which describes you best?',
    isMultiSelect: false,
    options: [
      'Planner (Schedule Everything)',
      'Flexible (Loose Plan)',
      'Deadline-Driven',
      'Mood-Driven',
    ],
  ),
];
