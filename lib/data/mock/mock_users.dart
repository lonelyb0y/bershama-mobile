import '../../models/app_user.dart';
import '../../models/role.dart';

/// Figma demo accounts (no real auth; demo mode).
const List<AppUser> mockUsers = <AppUser>[
  AppUser(
    name: 'Dr. Mariam Adel',
    email: 'mariam.adel@alshifa.example',
    role: Role.pharmacyManager,
    workplace: 'Al Shifa Pharmacy',
    id: 'demo-pharmacy',
  ),
  AppUser(
    name: 'Omar Mostafa',
    email: 'omar.mostafa@obour.example',
    role: Role.warehouseAdmin,
    workplace: 'El Obour distribution hub',
    id: 'demo-warehouse',
  ),
  AppUser(
    name: 'Salma Nabil',
    email: 'salma.nabil@fleet.example',
    role: Role.dispatcher,
    workplace: 'Cairo fleet control',
    id: 'demo-dispatcher',
  ),
  AppUser(
    name: 'Ahmed Hassan',
    email: 'ahmed.hassan@cargo.example',
    role: Role.driver,
    workplace: 'CAI-214 · Cairo East',
    id: 'demo-driver',
  ),
];
