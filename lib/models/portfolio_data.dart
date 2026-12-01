import 'package:my_portfolio_app/models/project_model.dart';
import 'package:my_portfolio_app/models/skill_model.dart';

import '../core/utils.dart';
import 'certificate.dart';
import 'experience.dart';
import 'link_item.dart';
import 'profile.dart';


class PortfolioData {
  Profile profile;
  List<Skill> skills;
  List<Project> projects;
  List<Experience> experiences;
  List<Certificate> certificates;
  List<LinkItem> links;

  PortfolioData({
    required this.profile,
    required this.skills,
    required this.projects,
    required this.experiences,
    required this.certificates,
    required this.links,
  });

  factory PortfolioData.fromMap(Map<String, dynamic> m) => PortfolioData(
    profile: Profile.fromMap(Map<String, dynamic>.from((m['profile'] ?? {}) as Map)),
    skills: parseList(m['skills'], Skill.fromMap),
    projects: parseList(m['projects'], Project.fromMap),
    experiences: parseList(m['experiences'], Experience.fromMap),
    certificates: parseList(m['certificates'], Certificate.fromMap),
    links: parseList(m['links'], LinkItem.fromMap),
  );

  Map<String, dynamic> toMap() => {
    'profile': profile.toMap(),
    'skills': skills.map((e) => e.toMap()).toList(),
    'projects': projects.map((e) => e.toMap()).toList(),
    'experiences': experiences.map((e) => e.toMap()).toList(),
    'certificates': certificates.map((e) => e.toMap()).toList(),
    'links': links.map((e) => e.toMap()).toList(),
  };

  /// Default content (same as the design video).
  factory PortfolioData.seed() => PortfolioData(
    profile: Profile(
      brand: 'Ali.dev',
      name: 'Ali Raza',
      role: 'Full-Stack Developer & UI Designer',
      tagline: 'I craft fast, accessible and beautiful digital products.',
      about:
      "I'm a developer from Multan, Pakistan with 5+ years of experience building web and mobile products. I love clean code, thoughtful design and mentoring juniors.",
      email: 'hello@example.com',
      phone: '+92 300 1234567',
      whatsapp: '923001234567',
      location: 'Multan, Pakistan',
      years: 5,
      clients: 25,
      typingWords: ['fast web apps', 'beautiful interfaces', 'scalable APIs', 'mobile experiences'],
    ),
    skills: [
      Skill(name: 'JavaScript / TypeScript', level: 92),
      Skill(name: 'React & Next.js', level: 90),
      Skill(name: 'Node.js & APIs', level: 85),
      Skill(name: 'UI / UX Design', level: 80),
      Skill(name: 'Databases', level: 78),
      Skill(name: 'DevOps & Cloud', level: 70),
    ],
    projects: [
      Project(title: 'E-Commerce Store', category: 'Web', tags: ['React', 'Node', 'Stripe'],
          description: 'Full online store with cart, payments and an admin dashboard.'),
      Project(title: 'Fitness Tracker', category: 'Mobile', tags: ['Flutter', 'Firebase'],
          description: 'Workout and progress tracker with charts and reminders.'),
      Project(title: 'Brand Identity Kit', category: 'Design', tags: ['Figma', 'Branding'],
          description: 'Logo, color system and guidelines for a startup.'),
      Project(title: 'Analytics Dashboard', category: 'Web', tags: ['Next.js', 'D3'],
          description: 'Realtime analytics dashboard with custom charts.'),
      Project(title: 'Travel Companion', category: 'Mobile', tags: ['Flutter', 'Maps'],
          description: 'Trip planner with offline maps.'),
      Project(title: 'UI Component Library', category: 'Design', tags: ['Figma', 'Storybook'],
          description: 'Reusable design system used across 5 products.'),
    ],
    experiences: [
      Experience(title: 'Senior Developer', company: 'TechNova', period: '2023 – Present',
          description: 'Lead a team of 5 and shipped a SaaS platform used by 20k users.'),
      Experience(title: 'Frontend Developer', company: 'PixelWorks', period: '2021 – 2023',
          description: 'Built design systems and cut page load time by 45%.'),
      Experience(title: 'BSc Computer Science', company: 'BZU Multan', period: '2017 – 2021',
          description: 'Graduated with distinction.'),
    ],
    certificates: [
      Certificate(title: 'Google UX Design', issuer: 'Google', year: '2023'),
      Certificate(title: 'Meta Front-End Developer', issuer: 'Meta', year: '2022'),
      Certificate(title: 'AWS Cloud Practitioner', issuer: 'Amazon', year: '2022'),
      Certificate(title: 'Firebase Essentials', issuer: 'Google', year: '2021'),
    ],
    links: [
      LinkItem(title: 'GitHub', url: 'github.com'),
      LinkItem(title: 'LinkedIn', url: 'linkedin.com'),
      LinkItem(title: 'YouTube', url: 'youtube.com'),
      LinkItem(title: 'Facebook', url: 'facebook.com'),
    ],
  );
}