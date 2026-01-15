import '../models/job.dart';

class JobStore {
  static final List<Job> jobs = [
    Job(
      id: '1',
      type: 'Limpieza',
      title: 'Limpieza de departamento',
      description: 'Limpieza general de 1 cuarto y sala.',
      pay: '50',
      zone: 'Andahuaylas - Centro',
      employerId: 'demo',
      createdAt: DateTime.now(),
    ),
    Job(
      id: '2',
      type: 'Mudanza',
      title: 'Mudanza (cargar cajas)',
      description: 'Ayuda para mover cajas y algunas cosas pesadas.',
      pay: '80',
      zone: 'Andahuaylas - Talavera',
      employerId: 'demo',
      createdAt: DateTime.now(),
    ),
  ];

  static void add(Job job) {
    jobs.insert(0, job);
  }
}
