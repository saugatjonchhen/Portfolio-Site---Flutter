# 🧑‍💻 Saugat Jonchhen/saugat.john09 - Personal Portfolio Website

### Modern, Component-Driven, and Responsive Web Presence

---

## 📄 Project Description

This project is a personal portfolio website designed to serve as a comprehensive, modern, and high-performance showcase of my skills, professional experience, and technical abilities.

Built as a Single-Page Application (SPA), the site prioritizes user experience with a clean, developer-centric design, fast load times, and complete responsiveness across desktop, tablet, and mobile devices.

### Key Sections:

1.  **Home:** Projects, experience, skills, education, certifications, blogs and contact on one page, beside a profile panel that stays in place. The career chart in the panel follows the job being read. `/portfolio`, `/resume` and `/blogs` open this page at the matching section.
2.  **Project pages** (`/projects/<id>`): Screenshots, details and the story of each project.
3.  **Blog posts** (`/blogs/<id>`): Articles with a contents list that follows the reader.

### Updating the content:

Edit the files in `assets/data/`, then push to rebuild the site.

*   `experience.json`: `duration` draws the career chart. Write it as `November 2024 – Present`.
*   `projects.json`: `featured` shows a project large on the home page. `screenshots` lists image paths, and `screenshotRatio` is their width divided by height (0.46 if left out). Set `sampleScreenshots` to `false` once the images are real, which removes the "Sample screens" caption. `role`, `problem`, `work` and `result` appear on the project page when filled in.
*   `skills.json`, `education.json` and `certifications.json`: shown as written. A certification's `url` adds a "Show credential" link.

Blog posts are in `lib/data/content/blog_content.dart`.

The resumes are the PDFs in `web/cv/`. Replace a file and keep its name to update it.

---

## 🛠 Technology & Architecture

The entire front-end of this personal website is built using **Flutter**. This choice was made to leverage a single codebase for high-quality, native-level performance and design consistency across all target platforms (Web, Mobile).

| Category | Technology / Library | Purpose |
| :--- | :--- | :--- |
| **Framework** | **Flutter** (3.x+) | Primary UI toolkit, ensuring a single codebase for Web and Mobile. |
| **Language** | **Dart** | High-level, optimized language for the Flutter framework. |
| **Routing** | `go_router` | Handles declarative navigation and deep linking for clean, shareable URLs (e.g., `/blogs/123`). |
| **Layout** | **Custom Responsive Utilities** | Uses `LayoutBuilder` and custom size breakpoints to adapt content, column count, and padding for optimal viewing on any device. |
| **UI/Design** | **Material Design 3** | Adheres to modern design principles, supporting a consistent, aesthetic theme (including dark mode compatibility). |
| **Deployment** | Web (SPA) / Android (APK) | Built to be easily deployed to hosting services like GitHub Pages or Firebase Hosting, and packaged as a mobile application. |

---

## 📂 Folder Structure

The project employs a clear feature-based folder structure to maintain separation of concerns:

```text
lib/
├── core/
│   ├── constants/      # Name, links and the wide-layout breakpoint
│   ├── utils/          # Date and article parsing
│   └── theme/          # Dark and light themes
├── data/
│   ├── content/        # Blog posts
│   ├── models/         # Data models (Project, Experience, etc.)
│   └── services/       # Loads the JSON files in assets/data
├── presentation/       # home_page, project_page, blog_post_page
│   └── components/     # Shared widgets (side panel, career chart, links)
├── providers/          # Riverpod state
├── router/             # Routes
└── main.dart           # Application entry point
```
