# HealUp - Doctor Patient Appointment Management

A comprehensive Flutter mobile application for managing doctor-patient appointments with real-time notifications and modern UI design.

## Features

### 🔐 Authentication & Roles
- **Dual User System**: Separate interfaces for patients and doctors
- **Firebase Authentication**: Secure email/password login
- **Role-based Navigation**: Automatic routing based on user type

### 👥 Patient Features
- **Doctor Discovery**: Browse and search doctors by specialization
- **Appointment Booking**: Schedule appointments with available time slots
- **Appointment Management**: View upcoming, past, and pending appointments
- **Real-time Notifications**: Get notified about appointment confirmations and reminders
- **Profile Management**: Update personal and medical information

### 👨‍⚕️ Doctor Features
- **Appointment Management**: View and manage patient appointments
- **Availability Control**: Set working days and time slots
- **Patient Communication**: Accept/reject appointment requests
- **Profile Customization**: Update professional information and consultation details
- **Dashboard Analytics**: View appointment statistics and upcoming schedules

### 🔔 Notification System
- **Firebase Cloud Messaging (FCM)**: Push notifications for real-time updates
- **Local Notifications**: Appointment reminders and alerts
- **In-app Notifications**: Centralized notification center

### 🎨 Modern UI/UX
- **Material 3 Design**: Clean, modern interface following latest design guidelines
- **Responsive Layout**: Optimized for different screen sizes
- **Dark/Light Theme**: System-based theme switching
- **Intuitive Navigation**: Bottom navigation and drawer menus

## Tech Stack

- **Framework**: Flutter 3.8.1+
- **State Management**: Riverpod 2.4.9
- **Backend**: Firebase (Authentication, Firestore, Cloud Messaging)
- **Notifications**: Firebase Cloud Messaging + flutter_local_notifications
- **UI**: Material 3 + Google Fonts
- **Date/Time**: intl package

## Project Structure

```
lib/
├── models/                 # Data models
│   ├── user_model.dart
│   ├── doctor_model.dart
│   ├── patient_model.dart
│   ├── appointment_model.dart
│   └── notification_model.dart
├── services/              # Business logic services
│   ├── firebase_service.dart
│   ├── auth_service.dart
│   ├── database_service.dart
│   ├── notification_service.dart
│   └── data_seeding_service.dart
├── providers/             # Riverpod state management
│   ├── auth_provider.dart
│   ├── doctor_provider.dart
│   ├── patient_provider.dart
│   ├── appointment_provider.dart
│   └── notification_provider.dart
├── screens/               # UI screens
│   ├── auth/             # Authentication screens
│   ├── patient/          # Patient-specific screens
│   ├── doctor/           # Doctor-specific screens
│   └── splash_screen.dart
├── widgets/              # Reusable UI components
│   └── common/
├── theme/                # App theming
│   └── app_theme.dart
├── navigation/           # App routing
│   └── app_router.dart
└── main.dart
```

## Setup Instructions

### Prerequisites
- Flutter SDK 3.8.1 or higher
- Dart SDK 3.0.0 or higher
- Firebase project setup
- Android Studio / VS Code with Flutter extensions

### 1. Clone the Repository
```bash
git clone <repository-url>
cd healup
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Setup

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project named "healup" (or your preferred name)
3. Enable Authentication, Firestore Database, and Cloud Messaging

#### Configure Firebase for Flutter
1. **Android Setup**:
   - Download `google-services.json` from Firebase Console
   - Place it in `android/app/` directory
   - Update `android/app/build.gradle` with your Firebase project configuration

2. **iOS Setup**:
   - Download `GoogleService-Info.plist` from Firebase Console
   - Add it to `ios/Runner/` directory in Xcode
   - Update `ios/Runner/Info.plist` with necessary configurations

3. **Update Firebase Options**:
   - Replace the placeholder values in `lib/firebase_options.dart` with your actual Firebase configuration
   - You can use FlutterFire CLI: `flutterfire configure`

### 4. Configure Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own user document
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Doctors can read/write their own doctor document
    match /doctors/{doctorId} {
      allow read, write: if request.auth != null && request.auth.uid == doctorId;
    }
    
    // Patients can read/write their own patient document
    match /patients/{patientId} {
      allow read, write: if request.auth != null && request.auth.uid == patientId;
    }
    
    // Appointments: patients can read their own, doctors can read their own
    match /appointments/{appointmentId} {
      allow read, write: if request.auth != null && 
        (resource.data.patientId == request.auth.uid || 
         resource.data.doctorId == request.auth.uid);
    }
    
    // Notifications: users can read their own notifications
    match /notifications/{notificationId} {
      allow read, write: if request.auth != null && 
        resource.data.userId == request.auth.uid;
    }
    
    // Public read access to doctors list
    match /doctors/{document=**} {
      allow read: if request.auth != null;
    }
  }
}
```

### 5. Run the Application

```bash
# For Android
flutter run

# For iOS
flutter run -d ios

# For Web
flutter run -d web
```

## Usage

### For Patients
1. **Sign Up**: Choose "I am a Patient" and create an account
2. **Browse Doctors**: Search and filter doctors by specialization
3. **Book Appointment**: Select date, time, and provide reason for visit
4. **Manage Appointments**: View upcoming and past appointments
5. **Update Profile**: Add medical history, allergies, and contact information

### For Doctors
1. **Sign Up**: Choose "I am a Doctor" and create an account
2. **Set Availability**: Configure working days and time slots
3. **Manage Appointments**: Accept/reject appointment requests
4. **Update Profile**: Add specialization, bio, and consultation details
5. **View Dashboard**: Monitor appointment statistics and upcoming schedules

## Key Features Implementation

### Real-time Data Sync
- Uses Firestore streams for real-time updates
- Automatic UI refresh when data changes
- Optimistic updates for better user experience

### Notification System
- **Local Notifications**: Scheduled reminders for appointments
- **Push Notifications**: Real-time updates via FCM
- **In-app Notifications**: Centralized notification center

### State Management
- **Riverpod**: Reactive state management
- **Providers**: Organized by feature (auth, doctors, appointments, etc.)
- **AsyncValue**: Proper loading and error states

### UI/UX Design
- **Material 3**: Modern design system
- **Responsive**: Works on different screen sizes
- **Accessibility**: Screen reader support and proper contrast
- **Custom Components**: Reusable UI elements

## Testing the Complete Flow

1. **Doctor Registration**:
   - Sign up as a doctor
   - Set specialization and availability
   - Configure consultation details

2. **Patient Registration**:
   - Sign up as a patient
   - Complete profile with medical information

3. **Appointment Booking**:
   - Patient browses available doctors
   - Selects doctor and time slot
   - Books appointment with reason

4. **Appointment Management**:
   - Doctor receives notification
   - Doctor accepts/rejects appointment
   - Patient receives confirmation

5. **Notifications**:
   - Real-time updates via FCM
   - Local reminders for upcoming appointments
   - In-app notification center

## Troubleshooting

### Common Issues

1. **Firebase Configuration**:
   - Ensure `google-services.json` and `GoogleService-Info.plist` are properly placed
   - Check Firebase project settings and API keys

2. **Build Errors**:
   - Run `flutter clean` and `flutter pub get`
   - Check Flutter and Dart SDK versions

3. **Notification Issues**:
   - Verify FCM setup and permissions
   - Check device notification settings

4. **Database Errors**:
   - Ensure Firestore security rules are properly configured
   - Check Firebase project permissions

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions, please open an issue in the repository or contact the development team.

---

**HealUp** - Your Health, Our Priority 🏥