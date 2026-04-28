# Noodle Learning System

Noodle Learning System is a modern, responsive Learning Management System (LMS) built with C# and ASP.NET Web Forms. Designed for educational institutions and online learning platforms, Noodle provides a robust platform for course delivery, student engagement, and administrative oversight.

## 🚀 Features

### Role-Based Access Control
Noodle Learning System supports three distinct user roles, each with tailored dashboards and capabilities:
- **Admins**: Full oversight of the platform. Can manage all users, oversee all courses and lessons, and handle platform-wide administrative tasks.
- **Lecturers**: Course creators and managers. Can create new courses, upload lessons, manage multimedia content, and monitor their students' progress.
- **Members (Students)**: Learners who can enroll in courses, access the Virtual Lab, view lessons via a dedicated `LessonView`, and track their own learning journey.

### Core Functionality
- **Course Catalog & Enrollment**: Users can browse available courses, view detailed course information, and enroll.
- **Virtual Lab**: An interactive environment (`VirtualLab.aspx`) designed to give students hands-on learning experiences.
- **Customer Support**: An integrated support portal allowing users to reach out for assistance.
- **Profile Management**: Personalized profiles for all users to manage their details and preferences.

### Security & Architecture
- **Session & BFCache Guard**: Implements a strict client-side and server-side session validation to prevent unauthorized access via browser history (Back-Forward Cache).
- **Secure Authentication**: Robust user registration, login, and session management (`CheckSession.aspx`).
- **Database Driven**: Uses a relational SQL database structure, with initialization and migration scripts provided out-of-the-box.

## 🛠 Tech Stack

- **Framework**: .NET Framework 4.8 / ASP.NET Web Forms
- **Language**: C#
- **Frontend**: HTML5, CSS3 (Custom `site.css`), JavaScript
- **Database**: Microsoft SQL Server (ADO.NET via `DB.cs`)
- **Typography**: Space Mono & Inter (Google Fonts)

## 📂 Project Structure

```text
Noodle Final/
├── Admin/          # Administrative dashboards and management tools
├── App_Data/       # SQL setup scripts (e.g., SetupNoodleDB.sql)
├── Auth/           # Login, Registration, and Session management
├── Content/        # CSS stylesheets and global design tokens
├── Courses/        # Public course catalog, details, and Virtual Lab
├── Include/        # Core backend utilities (DB.cs, Auth.cs, IdHelper.cs)
├── Lecturer/       # Instructor dashboards, course, and content management
├── Member/         # Student dashboards and lesson viewers
└── Support/        # Customer support portal
```

## ⚙️ Getting Started

### Prerequisites
- Visual Studio 2022 (or equivalent) with ASP.NET and web development workloads installed.
- Microsoft SQL Server (LocalDB or full instance).

### Installation & Setup
1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/noodle-learning-system.git
   ```
2. **Open the Solution:**
   Open `NoodleLearningSystem.sln` in Visual Studio.
3. **Database Setup:**
   Navigate to the `App_Data` folder. Run the SQL scripts in your SQL Server instance in the following order to build the necessary schema:
   - `SetupNoodleDB.sql`
   - `SetupContentSchema.sql`
   - *Any other relevant migration scripts.*
4. **Configure Connection:**
   Update the database connection string in `Web.config` to point to your SQL Server instance.
5. **Run the Application:**
   Press `F5` or click **Start** in Visual Studio to launch the application in IIS Express.

## 🛡️ Security Note

Noodle Learning System includes custom client-side scripts to guard against BFCache bypasses on protected routes. If a user logs out and attempts to use the browser's "Back" button to view a cached authenticated page, the system will seamlessly intercept the load and redirect them to the login screen.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.
