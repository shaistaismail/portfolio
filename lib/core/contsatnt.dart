class SectionDef {
  final String id;
  final String label;
  const SectionDef(this.id, this.label);
}

/// Order shown in the hamburger menu.
const kMenuSections = <SectionDef>[
  SectionDef('about', 'About'),
  SectionDef('skills', 'Skills'),
  SectionDef('projects', 'Projects'),
  SectionDef('experience', 'Experience'),
  SectionDef('certificates', 'Certificates'),
  SectionDef('cv', 'CV'),
  SectionDef('links', 'Links'),
  SectionDef('clients', 'Clients'),
  SectionDef('contact', 'Contact'),
];

enum ManageTab {
  profile('👤', 'Profile'),
  skills('', 'Skills'),
  projects('', 'Projects'),
  experience('', 'Experience'),
  certificates('', 'Certificates'),
  links('', 'Links'),
  uploads('📁', 'Uploads'),
  backup('💾', 'Backup');

  final String emoji;
  final String label;
  const ManageTab(this.emoji, this.label);
}

const kMaxCvBytes = 1536 * 1024; // 1.5 MB