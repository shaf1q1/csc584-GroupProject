
# ResidenceVoice — Automated Hostel Maintenance & Ticketing System

**ResidenceVoice** (*E-Aduan Kolej System*) is a Java EE (Jakarta EE) web-based residential college maintenance management system built using the **Model-View-Controller (MVC)** architectural pattern, **Servlets & JSP**, and **Apache Derby (Java DB)**.

The system automates complaint routing, priority classification, duplicate detection, and workload-balanced technician assignment across residential blocks.

---

## Core System Features

### 1. Role-Based Portals
* **Student Resident Portal:** Submit maintenance tickets with photo evidence, receive proactive warnings for existing active room complaints, track live repair timelines, cancel pending tickets, and submit post-repair quality ratings (or reopen unresolved tickets).
* **Technical Staff Portal:** View personal assigned repair queues automatically sorted by priority (`HIGH` → `MEDIUM` → `LOW`), inspect photo evidence, and update repair statuses (`Pending`, `In Progress`, `Resolved`) with audit remarks.
* **College Admin Portal:** Monitor real-time maintenance analytics by block and damage category, track 24-hour SLA compliance, moderate and delete flagged duplicate submissions, reassign tickets across units, manage technician accounts (CRUD), publish block-targeted maintenance notices, and export CSV reports.

### 2. Automated Routing & Load-Balancing Engine
When a student submits a complaint, `TicketDAO` executes three automated rules:
1. **Priority & Unit Classification:**
   * **Electrical** → `HIGH` Priority → `Electrical Unit`
   * **Plumbing** → `MEDIUM` Priority → `Plumbing Unit`
   * **Civil & Structure** → `MEDIUM` Priority → `Civil & Structure Unit`
   * **Furniture** → `LOW` Priority → `Carpentry Unit`
2. **Least-Loaded Technician Assignment:** Queries active (`<> 'Resolved'`), non-duplicate tickets per technician (`LEFT JOIN` on `ASSIGNED_TECH_ID`) and automatically assigns the new ticket to the technician with the lowest active workload in the target unit.
3. **Duplicate Ticket Detection:** Checks if an unresolved ticket already exists for the same residential block, room number, and damage category, flagging duplicates (`IS_DUPLICATE = TRUE`) to keep technician queues clean.

### 3. Persistent Image Storage & Streaming
* Uploaded damage evidence photos are stored outside the build output directory (`${user.home}/ResidenceVoice_Uploads`) so files persist across project rebuilds.
* `ImageServlet` streams images securely to `ticket-details.jsp` with full-screen zoom preview support.

---

## Technology Stack

* **Backend:** Java, Jakarta/Java EE Servlets (`@WebServlet`, `@MultipartConfig`), JDBC
* **Frontend:** JSP (JavaServer Pages), HTML5, CSS3, Vanilla JavaScript
* **Database:** Apache Derby (Java DB)
* **Application Server:** GlassFish / Payara Server
* **IDE:** Apache NetBeans

---

## Project Structure

```text
ResidenceVoice/
├── src/java/com/residencevoice/
│   ├── controller/
│   │   ├── AdminServlet.java         # Admin analytics, staff CRUD & ticket moderation
│   │   ├── ImageServlet.java         # Streams uploaded damage photos from disk
│   │   ├── LoginServlet.java         # Role-based authentication
│   │   ├── LogoutServlet.java        # Session invalidation
│   │   ├── RegisterServlet.java      # Student self-registration
│   │   ├── ReportServlet.java        # CSV maintenance report generator
│   │   ├── StudentServlet.java       # Student ticket CRUD, file upload & ratings
│   │   └── TechnicianServlet.java    # Technician work queue & status updates
│   ├── dao/
│   │   ├── NoticeDAO.java            # Block-targeted maintenance notices
│   │   ├── TicketDAO.java            # Auto-routing, load balancing, SLA & audit logs
│   │   └── UserDAO.java              # User authentication & staff management
│   ├── model/
│   │   ├── Notice.java
│   │   ├── Ticket.java
│   │   ├── TicketLog.java
│   │   └── User.java
│   └── util/
│       └── DBConnection.java         # Apache Derby JDBC connection manager
└── web/
    ├── admin/
    │   ├── admin-dashboard.jsp
    │   └── admin-tickets.jsp
    ├── student/
    │   ├── student-create.jsp
    │   ├── student-dashboard.jsp
    │   └── student-profile.jsp
    ├── technician/
    │   └── technician-dashboard.jsp
    ├── css/
    │   └── style.css
    ├── index.jsp
    ├── register.jsp
    └── ticket-details.jsp