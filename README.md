# ElevateHire

**Intelligent Placement System for Colleges and Students**

ElevateHire is a comprehensive placement management system that connects colleges, students, and recruiters through an intelligent platform designed to streamline the recruitment process.

## 🚀 Features

### For Colleges
- **Student Management**: Complete student database with academic records
- **Event Management**: Organize placement drives, workshops, and career fairs
- **Assessment System**: Create and manage skill assessments
- **Communication Tools**: Bulk messaging and notifications
- **Analytics Dashboard**: Track placement statistics and performance
- **Email Integration**: Automated email notifications using Resend

### For Students
- **Smart Registration**: Auto-college linking based on email domain
- **Complete Profile System**: Academic history, skills, projects, achievements
- **Profile Photo Upload**: Professional profile pictures
- **Dashboard**: Personal academic information and quick actions
- **Multi-step Onboarding**: Guided registration and profile completion

### For Recruiters
- **Company Profiles**: Detailed company information and requirements
- **Student Discovery**: Advanced filtering and search capabilities
- **Application Management**: Track and manage recruitment processes

## 🛠️ Technology Stack

### Frontend
- **Flutter** - Cross-platform mobile and web application
- **Riverpod** - State management
- **Supabase Flutter** - Backend integration
- **Google Fonts** - Typography
- **File Picker** - Image and file uploads

### Backend
- **Supabase** - Backend-as-a-Service
- **PostgreSQL** - Database with Row Level Security
- **Edge Functions** - Serverless functions for business logic
- **Resend** - Email service integration
- **Real-time subscriptions** - Live updates

## 📁 Project Structure

```
ElevateHire/
├── frontend/                 # Flutter application
│   ├── lib/
│   │   ├── core/            # Core utilities and services
│   │   ├── features/        # Feature-based modules
│   │   │   ├── auth/        # Authentication
│   │   │   ├── college/     # College management
│   │   │   └── student/     # Student features
│   │   └── main.dart        # App entry point
│   └── pubspec.yaml         # Dependencies
├── backend/                 # Backend configuration
│   ├── supabase/           # Supabase functions
│   ├── migrations/         # Database migrations
│   └── setup scripts/      # Database setup
└── docs/                   # Documentation
```

## 🚀 Quick Start

### Prerequisites
- Flutter SDK (>=3.9.2)
- Supabase account
- Resend account (for email features)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/chatbca/ElevateHire.git
   cd ElevateHire
   ```

2. **Setup Frontend**
   ```bash
   cd frontend
   flutter pub get
   ```

3. **Configure Supabase**
   - Create a new Supabase project
   - Run the database setup scripts from `/backend/`
   - Update Supabase credentials in `main.dart`

4. **Deploy Edge Functions**
   ```bash
   cd backend
   # Deploy functions using Supabase CLI
   supabase functions deploy
   ```

5. **Run the Application**
   ```bash
   cd frontend
   flutter run
   ```

## 📊 Database Schema

The system uses a comprehensive database schema with:
- **Organizations**: Colleges and companies
- **Profiles**: User profiles with role-based access
- **College Structure**: Departments, programs, and batches
- **Events & Assessments**: Placement activities
- **Communication**: Messages and notifications

## 🔐 Security Features

- **Row Level Security (RLS)**: Data isolation by organization
- **Role-based Access Control**: Student, College, Recruiter roles
- **Email Domain Verification**: Auto-college linking
- **Secure File Upload**: Profile images with Supabase Storage

## 📧 Email System

Integrated email system using Resend for:
- Student invitation emails
- Event notifications
- Assessment reminders
- Bulk messaging
- College notifications for new registrations

## 🎯 Key Achievements

### Student Registration System
- ✅ Multi-step registration with validation
- ✅ Auto-college detection from email domain
- ✅ Complete profile setup with image upload
- ✅ Academic details with department/program/batch
- ✅ Skills, projects, and achievements tracking

### College Management
- ✅ Real-time student management
- ✅ Event and assessment creation
- ✅ Bulk communication tools
- ✅ Analytics and reporting
- ✅ Email integration

### Technical Excellence
- ✅ Clean architecture with feature-based modules
- ✅ Comprehensive error handling
- ✅ Real-time updates with Supabase
- ✅ Responsive UI with Material Design
- ✅ Type-safe development with Dart

## 🔄 Recent Updates

### Student Registration System (Latest)
- **Multi-step Registration**: 3-step process with validation
- **Auto-college Linking**: Email domain-based college detection
- **Profile Completion**: 5-step profile setup with image upload
- **Academic Integration**: Department, program, and batch selection
- **College Notifications**: Automatic notifications when students register
- **Flexible Validation**: Handles missing academic data gracefully

## 🚧 Upcoming Features

- [ ] Complete notification system for colleges
- [ ] Advanced student dashboard with more features
- [ ] Recruiter portal and company management
- [ ] Advanced analytics and reporting
- [ ] Mobile app optimization
- [ ] Integration with job portals

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 📞 Support

For support and questions:
- Create an issue on GitHub
- Contact the development team

---

**ElevateHire** - Elevating careers through intelligent placement management.