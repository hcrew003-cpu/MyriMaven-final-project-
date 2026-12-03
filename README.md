
# Career Exploration Sandbox

An interactive, AI-assisted career exploration platform designed for post-secondary students and recent graduates who are uncertain about their career direction.

Developed as part of ENTR 3360 at Mount Royal University, Fall 2026.

## Live Application

- Production: https://career-exploration-sandbox.vercel.app/
- Repository: https://github.com/hcrew003-cpu/career-exploration-sandbox

The application is deployed through Vercel and uses Supabase for authentication and persistent data storage.

Test account credentials are provided privately in the final project submission and are intentionally excluded from this public repository.

---

## 1. Project Overview

### Problem

Post-secondary students and recent graduates often struggle to identify career opportunities that align with their interests, skills, personal goals, education and preferred working environments.

Traditional career exploration tools may provide limited personalization or present career recommendations without explaining why particular occupations are suitable.

### Solution

Career Exploration Sandbox combines occupational evidence from O*NET Web Services, structured career matching logic and AI-assisted guidance to help users explore potential career paths and understand how their personal preferences influence recommendations.

### Primary Users

- Post-secondary students
- Recent graduates
- Individuals exploring alternative career directions

The application supports independent career exploration rather than recruitment, hiring or professional career assessment.

---

## 2. Core Features

### Personalized Onboarding

Users create a career profile based on:

- Interests
- Self-assessed skills
- Work environment preferences
- Career goals
- Current career stage
- Education and optional career background

Profile information is saved to Supabase and can be updated after onboarding.

### Career Recommendations

- Personalized recommendations across the O*NET occupational catalogue.
- Career match percentages.
- Explanations of why occupations may or may not align with a user's profile.
- Identification of potential strengths and development areas.
- Optional consideration of education and career background.

### Career Exploration

- Search and filter occupational opportunities.
- View occupational descriptions, tasks, skills, knowledge, education requirements, work context and work styles where available.
- Explore related occupations.
- Review occupational wage and employment outlook information.
- Distinguish U.S. occupational evidence from Canadian career information.

### What-If Sandbox

Users can explore how hypothetical changes affect career recommendations by adjusting:

- Interests
- Skill proficiency
- Work preferences
- Career priorities

Scenarios can be saved and revisited without permanently changing the user's baseline career profile.

### Saved Careers and Comparisons

- Save and remove occupations.
- Compare career opportunities.
- Add personal career notes.
- Review previously viewed occupations.
- Access saved exploration activity through the dashboard.

### Maya AI Career Assistant

Maya provides conversational career exploration support using relevant profile information, selected occupations and hypothetical scenarios.

The assistant supports general career questions, personalized guidance and explanations of changes in What-If scenarios.

### AI Career Development Plans

Users can generate three actionable career development steps through a multi-agent AI workflow.

### Authentication and Privacy

- Email and password registration.
- Email and password sign-in.
- Google OAuth.
- Password recovery.
- Secure sign-out.
- Persistent user profiles.
- Privacy notice and consent workflow.
- User-specific data access through Supabase Row-Level Security.

---

## 3. Technology Stack

| Technology | Purpose |
|---|---|
| Next.js 16.3.8 | Application framework and server-side API routes |
| React 19.2.8 | Interactive user interface |
| TypeScript 5 | Type-safe application development |
| Supabase JS 2 | Authentication and database integration |
| PostgreSQL | Relational database |
| O*NET Web Services | Occupational evidence and career catalogue |
| Google Gemini Flash-Lite | AI career guidance and development plans |
| Lucide React | Interface icons |
| Vercel | Application hosting and deployment |
| GitHub | Source control and developer handoff |
| ESLint 9 | Code quality checks |

Exact installed dependency versions are recorded in package-lock.json.

---

## 4. Local Installation

### Prerequisites

- Git
- Node.js 20.9 or newer, preferably a supported LTS release
- npm
- A Supabase project
- An O*NET Web Services API key
- A Google Gemini API key

### Step 1: Clone the Repository

```bash
git clone https://github.com/hcrew003-cpu/career-exploration-sandbox.git
cd career-exploration-sandbox
```

### Step 2: Install Dependencies

```bash
npm ci
```

### Step 3: Configure Environment Variables

Create a file named `.env.local` in the project root.

```env
NEXT_PUBLIC_SUPABASE_URL=
NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=
SUPABASE_SERVICE_ROLE_KEY=
ONET_API_KEY=
ONET_IMPORT_SECRET=
GEMINI_API_KEY=
```

Replace the empty values with credentials from your own service accounts.

Do not commit this file to GitHub.

### Step 4: Configure the Database

Follow the database setup instructions in Section 6 before attempting the full authenticated application workflow.

### Step 5: Start the Development Server

```bash
npm run dev
```

Open:

http://localhost:3000

### Additional Development Commands

```bash
npm run lint
npm run build
npm run start
```

- `npm run lint` checks the source code using ESLint.
- `npm run build` creates a production build.
- `npm run start` serves the completed production build.

A successful production build is required before using `npm run start`.

---

## 5. Environment Variables

| Variable | Purpose | Where to Obtain |
|---|---|---|
| NEXT_PUBLIC_SUPABASE_URL | Supabase project URL | Supabase project settings or Connect panel |
| NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY | Public client authentication and database access | Supabase API Keys settings |
| SUPABASE_SERVICE_ROLE_KEY | Privileged server-side database operations | Supabase API Keys settings, legacy service role key |
| ONET_API_KEY | Access to O*NET Web Services | O*NET Web Services developer account |
| ONET_IMPORT_SECRET | Protects the administrative occupation import endpoint | Generate a unique, high-entropy secret |
| GEMINI_API_KEY | Access to Google Gemini | Google AI Studio |

### External Service Resources

- Supabase: https://supabase.com/
- O*NET Web Services: https://services.onetcenter.org/
- Google AI Studio: https://aistudio.google.com/
- Vercel: https://vercel.com/
- Cloudflare: https://www.cloudflare.com/

### Environment Variable Security

Only the Supabase URL and publishable key are intended for browser-side use.

The Supabase service role key, O*NET API key, Gemini API key and occupation import secret must remain server-side.

Never prefix private credentials with `NEXT_PUBLIC_`.

The repository excludes local environment files through `.gitignore`.

If a private credential is accidentally exposed, rotate it through the relevant service provider and update the deployment environment.

A secure import secret can be generated locally using:

```bash
node -e "console.log(require('crypto').randomBytes(32).toString('hex'))"
```

Store the generated value securely.

---

## 6. Database Setup

The application uses Supabase PostgreSQL and Supabase Auth.

### Database Files

| File | Purpose |
|---|---|
| database/schema.sql | Creates the application tables, constraints, indexes, RLS policies and table permissions |
| database/seed.sql | Populates verified interest, skill and goal reference data |
| database/queries.sql | Provides read-only verification and maintenance queries |

### Step 1: Create a Supabase Project

Create a new project through the Supabase dashboard.

### Step 2: Create the Database Schema

Open the Supabase SQL Editor and execute:

`database/schema.sql`

This script is intended for a new, empty Supabase project.

Do not execute it against the existing production database.

The schema has been reconstructed from the verified production database. It also includes narrower table-level permissions for new installations.

Fresh installation testing of the reconstructed schema remains outstanding.

### Step 3: Populate Reference Data

Execute:

`database/seed.sql`

Expected reference records:

| Reference Table | Records |
|---|---:|
| interests | 12 |
| skills | 8 |
| goals | 9 |
| Total | 29 |

The seed script does not contain personal information, authentication credentials or fabricated occupational evidence.

### Step 4: Configure Authentication

In the Supabase Authentication settings:

1. Enable the email authentication provider.
2. Configure email confirmation and password recovery.
3. Set the Site URL to the intended application URL.
4. Add the local development and production URLs to the allowed redirect configuration.
5. Enable Google OAuth if Google sign-in is required.

For Google OAuth, create OAuth credentials through Google Cloud and configure the client ID and client secret in Supabase.

Use the callback URL supplied by Supabase when configuring the Google OAuth application.

Authentication provider configuration is separate from the SQL schema.

### Step 5: Populate the Occupational Catalogue

Follow the O*NET import instructions in Section 7.

### Step 6: Create Test Accounts

Register test accounts through the application rather than manually inserting authentication records.

Complete onboarding using synthetic profile information.

Populate test accounts with saved careers, comparisons, notes and What-If scenarios.

### Step 7: Verify the Database

Use the read-only queries in:

`database/queries.sql`

Expected database structure:

- 14 public application tables.
- 26 indexes, including indexes created by primary key and unique constraints.
- 38 Row-Level Security policies.
- RLS enabled on all 14 public tables.

Test user isolation separately through authenticated accounts.

---

## 7. O*NET Occupational Catalogue

The application retrieves occupational evidence from O*NET Web Services rather than relying on a small collection of manually written careers.

At the time of project handoff, the production database contained:

| Catalogue Metric | Records |
|---|---:|
| Total occupations | 1,016 |
| Complete occupational records | 901 |
| Incomplete occupational records | 115 |

Incomplete records remain available for exploration, with missing evidence identified in the cache.

Catalogue counts may change as O*NET updates its data.

### Administrative Import Endpoint

```text
POST /api/onet/import
```

The endpoint requires an Authorization header containing the configured `ONET_IMPORT_SECRET`.

No request body is required.

Example for local development using a Bash-compatible terminal:

```bash
curl -X POST "http://localhost:3000/api/onet/import" \
  -H "Authorization: Bearer ${ONET_IMPORT_SECRET}"
```

Example using PowerShell:

```powershell
Invoke-RestMethod `
  -Method Post `
  -Uri "http://localhost:3000/api/onet/import" `
  -Headers @{
    Authorization = "Bearer $env:ONET_IMPORT_SECRET"
  }
```

The import secret must first be available as an environment variable in the terminal running the command.

Loading `.env.local` into Next.js does not automatically make its variables available in a separate terminal session.

For a deployed application, replace the local URL with the deployment URL.

### Import Behaviour

- Retrieves the occupational catalogue using pagination.
- Validates O*NET occupation code formats.
- Checks which occupations are already stored.
- Imports up to five missing occupations per request.
- Retrieves the occupation overview and seven evidence sections.
- Stores occupational evidence in Supabase.
- Records unavailable evidence sections when O*NET returns HTTP 422.
- Stops the current batch when an unexpected failure occurs.
- Uses request timeouts, delays and execution limits.

### Example Response

```json
{
  "totalCatalog": 1016,
  "importedThisBatch": 5,
  "remaining": 1011,
  "failures": []
}
```

This response is illustrative. Actual results depend on the current catalogue, existing cache and external API availability.

Repeat the import request until `remaining` reaches zero.

Review the `failures` array after each request.

If the import repeatedly fails or stops making progress, investigate the reported error before continuing. Avoid uncontrolled retry loops.

A complete fresh catalogue import requires many requests and may take considerable time.

### Occupational Evidence Sections

- Tasks
- Skills
- Knowledge
- Education
- Related occupations
- Work context
- Work styles

### Cache Management

Occupational evidence is stored in:

`public.onet_occupation_cache`

The occupation detail endpoint uses the following refresh intervals:

- Complete records: 30 days.
- Incomplete records: 1 hour.

The import endpoint skips existing records, including incomplete records. Existing occupational records are refreshed separately through the occupation detail endpoint.

Previously cached evidence may be retained when an external refresh fails.

---

## 8. Database Architecture

The database contains 14 application tables.

| Table | Purpose |
|---|---|
| users | Stores user profile information and links profiles to Supabase Auth |
| interests | Reference data for selectable interests |
| skills | Reference data for self-assessed skills |
| goals | Reference data for career goals |
| user_interests | Connects users to selected interests |
| user_skills | Stores user skill selections and proficiency levels |
| user_goals | Stores selected career goals and rankings |
| user_preferences | Stores six work environment preference values |
| saved_careers | Stores occupations saved by individual users |
| career_comparisons | Stores occupations selected for comparison |
| career_history | Stores previously viewed occupations |
| career_notes | Stores personal notes associated with occupations |
| what_if_scenarios | Stores hypothetical career exploration scenarios |
| onet_occupation_cache | Stores occupational evidence retrieved from O*NET |

### Database Relationships

```mermaid
erDiagram
    AUTH_USERS ||--o| USERS : authenticates
    USERS ||--o{ USER_INTERESTS : selects
    INTERESTS ||--o{ USER_INTERESTS : references
    USERS ||--o{ USER_SKILLS : assesses
    SKILLS ||--o{ USER_SKILLS : references
    USERS ||--o{ USER_GOALS : prioritizes
    GOALS ||--o{ USER_GOALS : references
    USERS ||--o| USER_PREFERENCES : configures
    USERS ||--o{ SAVED_CAREERS : saves
    USERS ||--o{ CAREER_COMPARISONS : compares
    AUTH_USERS ||--o{ CAREER_HISTORY : views
    AUTH_USERS ||--o{ CAREER_NOTES : writes
    AUTH_USERS ||--o{ WHAT_IF_SCENARIOS : creates
    ONET_OCCUPATION_CACHE {
        text occupation_code PK
        text title
        jsonb occupation_data
        boolean is_complete
    }
```

The diagram illustrates the main enforced foreign-key relationships.

Supabase manages the `auth.users` table separately from the 14 public application tables.

Occupational references use O*NET occupation codes. Saved careers, comparisons, history and notes are not connected to the occupational cache through enforced foreign-key constraints.

---

## 9. Application Architecture

```mermaid
flowchart TD
    A[User] --> B[Next.js and React Interface]
    B --> C[Career Context and Recommendation Hooks]
    B --> D[Supabase Auth]
    C --> E[Career Matching Logic]
    B --> F[Authenticated API Routes]
    C --> F
    B --> G[Supabase Database with RLS]
    F --> G
    F --> H[O*NET Web Services]
    F --> I[Google Gemini]
    H --> J[Occupation Cache]
    J --> E
    E --> K[Personalized Recommendations]
    K --> B
    I --> B
```

The application combines deterministic career matching, persistent user data, external occupational evidence and AI-generated guidance.

User-owned database operations are protected by Supabase authentication and RLS.

Privileged occupational cache operations are performed through server-side code.

---

## 10. Career Matching Logic

The recommendation system evaluates occupational evidence against the user's career profile.

The base matching score uses the following weighting:

| Matching Component | Weight |
|---|---:|
| Interests | 30% |
| Skills | 30% |
| Work preferences | 30% |
| Career goals | 10% |
| Total | 100% |

Optional career background information can also influence recommendation ranking.

The recommendation system evaluates the cached occupational catalogue rather than only a small predefined collection of careers.

### Work Preference Values

Work preferences are stored internally on a 0–100 scale and presented through a five-point interface.

| Preference | 0 | 100 |
|---|---|---|
| soloVsTeam | Independent | Team-oriented |
| structuredVsFlexible | Structured | Flexible |
| officeVsRemote | In-office | Remote |
| peopleVsTask | People-oriented | Tasks and systems |
| creativeVsAnalytical | Creative | Analytical |
| fastVsPredictable | Fast-paced | Predictable |

Skill proficiency is stored separately using a 1–5 scale.

### What-If Logic

The What-If Sandbox applies hypothetical profile adjustments and career priorities to the recommendation process.

Users can compare these results with their original recommendations without permanently changing their baseline profile.

### Interpretation

Match percentages represent application-generated estimates of alignment.

They are not statistically validated probabilities of career success, employment eligibility or professional suitability.

---

## 11. API Endpoints

The application contains ten server-side API endpoints.

| Method | Endpoint | Purpose | Access |
|---|---|---|---|
| GET | /api/onet | Searches O*NET occupations by keyword | Authenticated user |
| GET | /api/onet/catalog | Retrieves occupational catalogue information | Authenticated user |
| GET | /api/onet/cached-catalog | Retrieves cached occupational evidence | Authenticated user |
| GET | /api/onet/occupation | Retrieves or refreshes detailed occupational evidence | Authenticated user |
| GET | /api/onet/job-outlook | Retrieves occupational wage and outlook information | Authenticated user |
| POST | /api/onet/import | Imports missing occupations into the database | Administrative import secret |
| GET | /api/profile | Retrieves the authenticated user's career profile | Authenticated owner |
| GET | /api/saved-careers | Retrieves the authenticated user's saved occupations | Authenticated owner |
| POST | /api/maya | Generates conversational AI career guidance | Authenticated user |
| POST | /api/career-plan | Generates AI-assisted career development steps | Authenticated user |

### Example Query Parameters

```text
GET /api/onet?keyword=software
GET /api/onet/occupation?code=15-1252.00
GET /api/onet/job-outlook?code=15-1252.00
```

The keyword search endpoint remains available as an authenticated API. The current Explore interface primarily uses catalogue data and local filtering.

### Authentication

User-facing protected endpoints validate Supabase access tokens supplied through the Authorization header.

```text
Authorization: Bearer <supabase-access-token>
```

The administrative import endpoint uses a separate import secret rather than a regular student access token.

### Additional Database Operations

Profile updates, saved career modifications, comparisons, notes, history and scenario management also use the Supabase client directly.

These operations are protected through Supabase authentication and Row-Level Security rather than separate Next.js API endpoints for every database action.

---

## 12. AI Integration

The application uses Google Gemini for two primary AI features.

### Maya Career Assistant

Maya receives relevant career exploration context, which may include:

- Interests
- Skills
- Career goals
- Work preferences
- Career stage
- Selected occupational evidence
- Hypothetical scenario adjustments
- Recent conversation history

The assistant is instructed to distinguish baseline preferences from hypothetical scenario changes.

Preference slider directions are explicitly defined in the system prompt to improve interpretation accuracy.

The user's name and account email are not intentionally included in the structured Maya profile context.

Users should avoid entering sensitive personal information into AI conversations.

### Multi-Agent Career Development Workflow

The career development endpoint uses three specialized AI roles.

```mermaid
flowchart TD
    A[Career Profile and Occupational Evidence] --> B[Career Analyst]
    B --> C[Career Planner]
    C --> D[Quality Reviewer]
    D --> E[Structured Output Validation]
    E --> F[Three Career Development Steps]
    B -. Recoverable failure .-> G[Bounded Fallback]
    C -. Recoverable failure .-> G
    D -. Recoverable failure .-> G
    G --> E
```

#### Career Analyst

Identifies relevant strengths, development areas and limitations using the supplied profile and occupational evidence.

#### Career Planner

Develops three actionable career development steps.

#### Quality Reviewer

Reviews the proposed steps for relevance, personalization, unsupported claims and unrealistic recommendations.

#### Application Validation

The application validates the structure of the returned development steps before displaying them.

The workflow includes bounded execution time, controlled fallback behaviour and output limits.

The AI reviewer improves the generation process but does not independently guarantee factual accuracy.

### AI Cost and Usage Controls

- API keys remain server-side.
- AI endpoints require authentication.
- Conversation history and context length are bounded.
- Output token limits are applied.
- External requests use timeouts.
- Multi-agent retries and fallback behaviour are limited.
- Quota errors are handled.

At handoff, Gemini was configured using the free tier.

Application-level per-user rate limiting and a hard spending cap have not been implemented.

---

## 13. Security and Privacy

### Authentication

The application uses Supabase Auth for account registration, sign-in, Google OAuth, password recovery and session management.

A shared browser-side Supabase client is used to avoid competing authentication client instances.

### Row-Level Security

RLS is enabled on all 14 public application tables.

User-owned records are restricted through authenticated ownership policies.

Reference data is available to authenticated users through read-only policies.

The occupational cache does not have client-facing RLS policies and is accessed through privileged server-side operations.

### API Access Control

All ten API endpoints require either:

- A valid Supabase user access token; or
- The administrative occupation import secret.

### Privacy Notice and Consent

Users receive a data usage notice before registration.

Authenticated users must review and accept the privacy notice before accessing the main application interface.

Consent version and acceptance time are stored in Supabase user metadata.

The notice explains:

- What profile and exploration information is stored.
- The use of Supabase for persistent storage.
- The use of O*NET occupational evidence.
- The optional use of Google Gemini for AI guidance.
- The limitations of AI-generated career recommendations.

### Data Minimization

AI requests are constructed using relevant career exploration context rather than intentionally forwarding account credentials or the entire stored user profile.

The structured Maya profile context excludes the user's name and account email.

Server-side context selection and length restrictions reduce unnecessary information sent to the AI provider.

This does not guarantee complete anonymization because users may include personal information in conversation messages or other supplied content.

### Security Limitations

- Privacy consent is enforced through the application interface, not independently by every server endpoint.
- Consent metadata is not a tamper-proof audit record.
- The production database retains broader default table grants than the reconstructed installation schema.
- Account isolation has been functionally tested, but a comprehensive penetration test has not been conducted.
- Application-level per-user API rate limiting remains a future improvement.

---

## 14. Source Code Map

```text
career-exploration-sandbox/
├── database/
│   ├── schema.sql
│   ├── seed.sql
│   └── queries.sql
├── public/
├── src/
│   ├── app/
│   │   ├── api/
│   │   │   ├── career-plan/
│   │   │   ├── maya/
│   │   │   ├── onet/
│   │   │   ├── profile/
│   │   │   └── saved-careers/
│   │   └── page.tsx
│   ├── components/
│   ├── context/
│   ├── data/
│   ├── hooks/
│   ├── lib/
│   └── types/
├── .gitignore
├── next.config.ts
├── package.json
├── package-lock.json
├── tsconfig.json
└── README.md
```

The diagram focuses on the primary application structure rather than every repository file.

### Main Directories

| Directory | Responsibility |
|---|---|
| src/app | Next.js application entry points and API routes |
| src/components | User interface components and application views |
| src/context | Shared authentication, career profile and exploration state |
| src/data | Local application reference data |
| src/hooks | Reusable application logic and career recommendation hooks |
| src/lib | Supabase integration, matching logic, authentication helpers and database operations |
| src/types | TypeScript application definitions |
| database | Database setup and maintenance documentation |
| public | Public static assets |

### Important Files

| File | Responsibility |
|---|---|
| src/app/page.tsx | Main application navigation and authentication/privacy gating |
| src/context/CareerContext.tsx | Shared application state and user data coordination |
| src/hooks/useOnetRecommendations.ts | Catalogue retrieval and personalized career ranking |
| src/lib/onetMatching.ts | Career matching calculations |
| src/lib/supabase.ts | Shared browser-side Supabase client |
| src/lib/supabaseAdmin.ts | Privileged server-side Supabase client |
| src/lib/apiAuth.ts | Protected API authentication helper |
| src/lib/authenticatedFetch.ts | Authenticated application API requests |
| src/lib/profile.ts | User profile retrieval and persistence |
| src/lib/savedCareers.ts | Saved career retrieval and management |
| src/components/AuthView.tsx | Registration, login and password recovery |
| src/components/PrivacyConsent.tsx | Privacy notice and consent workflow |
| src/components/WhatIfView.tsx | Hypothetical career exploration |
| src/components/MayaDrawer.tsx | Conversational AI interface |
| src/app/api/maya/route.ts | Maya AI request processing |
| src/app/api/career-plan/route.ts | Multi-agent career development workflow |
| src/app/api/onet/import/route.ts | Administrative occupational catalogue import |

An older nested `src/src/lib` directory remains in the repository. The primary Supabase client implementation is located in `src/lib/supabase.ts`.

---

## 15. Deployment

### Vercel Deployment

The production application is hosted through Vercel.

To create a separate deployment:

1. Create or sign in to a Vercel account.
2. Import the GitHub repository.
3. Select the Next.js framework configuration.
4. Use the repository root as the project root.
5. Configure all six required environment variables.
6. Deploy the application.
7. Update Supabase authentication URLs to include the new deployment.
8. Populate the occupational cache if using a new database.
9. Test authentication and the complete career exploration workflow.

Vercel automatically creates new deployments when changes are pushed to the connected production branch, subject to the project's deployment configuration.

Environment variable changes may require a new deployment before becoming active.

### Production URL

https://career-exploration-sandbox.vercel.app/

### Cloudflare Custom Domain Configuration

A custom domain can be connected to the existing Vercel deployment using Cloudflare for DNS management.

Suggested configuration:

1. Obtain a domain and add it to Cloudflare.
2. Configure the domain's nameservers as instructed by Cloudflare.
3. Add the custom domain through Vercel's project domain settings.
4. Copy the DNS records provided by Vercel into Cloudflare.
5. Initially configure the relevant records as DNS-only.
6. Wait for Vercel to verify the domain and provision HTTPS.
7. Update Supabase Site URL and allowed redirect URLs.
8. Test email authentication, Google OAuth, password recovery and the complete application workflow on the custom domain.
9. Retain the Vercel deployment URL as a backup.

Use the DNS values supplied by Vercel rather than assuming fixed IP addresses or CNAME targets.

The production Vercel deployment has been tested. Cloudflare custom-domain configuration has not been implemented or independently tested at the time of this documentation.

---

## 16. Testing and Validation

Development included iterative functional testing, client feedback and regression testing.

### Career Matching

- Tested nine representative career profiles.
- Compared recommendations with optional career background enabled and disabled.
- Verified catalogue-wide recommendation generation.
- Tested changes to What-If preferences, interests and skills.

### Authentication

- Email and password registration and sign-in.
- Google OAuth.
- Password recovery.
- Sign-out and subsequent sign-in.
- Session persistence.
- Authenticated API access.
- Rejection of unauthorized API requests.

### Database Persistence

- Profile creation and updates.
- Saved career persistence.
- Career comparisons.
- Career notes.
- Career history.
- Saved What-If scenarios.
- Data persistence after refresh and sign-in.

### Security

- Verified RLS was enabled on all 14 public application tables.
- Reviewed 38 RLS policies.
- Tested separation of user data across different authenticated accounts.
- Verified authentication requirements for protected API endpoints.
- Reviewed server-side credential handling.

### AI Features

- General career questions.
- Personalized career guidance.
- Occupation-specific guidance.
- Follow-up conversations.
- Interpretation of What-If scenarios.
- Preference slider interpretation.
- Multi-agent career development generation.
- Verification of agent execution through deployment logs.

### External API Resilience

- Tested unavailable occupational evidence.
- Tested incomplete occupation records.
- Tested simulated occupational outlook failure.
- Verified handling of cached occupational information.

### Privacy

- Privacy notice display.
- Required consent checkbox.
- Consent acceptance and persistence.
- Declining consent and signing out.
- Consent behaviour for Google-authenticated accounts.
- Mobile privacy workflow.

### Mobile Responsiveness

The application was tested on a physical mobile device across the main career exploration workflow, including onboarding, recommendations, occupation details, saved careers, comparisons, What-If scenarios and Maya.

### Testing Scope

Testing focused on functional behaviour and the course project requirements.

A comprehensive automated test suite, independent security audit, large-scale load test and fresh-installation validation remain outstanding.

---

## 17. Known Limitations

### Career Matching Validation

The matching system uses structured scoring rules rather than a professionally validated career assessment.

Match percentages should be interpreted as exploratory indicators.

### Occupational Data Completeness

Some occupations have unavailable evidence sections.

Missing information may reduce recommendation precision and the detail available for individual occupations.

### Geographic Relevance

O*NET primarily represents the United States occupational system.

U.S. wage, education and employment outlook information may not directly represent Canadian labour market conditions.

### Performance

Evaluating more than 1,000 occupations increases initial loading time and may slow recommendation updates when users adjust What-If settings.

### AI Reliability

AI-generated explanations and development steps may contain inaccurate, incomplete or overly generalized information.

The multi-agent workflow reduces some generation risks but does not guarantee accuracy.

### External Service Dependencies

Application functionality depends on the availability and usage limits of Supabase, O*NET Web Services, Google Gemini and Vercel.

### Privacy and Security

Additional production hardening, independent security testing, server-side consent enforcement and per-user rate limiting would be appropriate before wider public adoption.

### Database Reproducibility

The reconstructed database scripts reflect the verified production structure, with intentional permission improvements for new installations.

A complete installation using a separate Supabase project has not yet been performed.

---

## 18. Future Development

Potential improvements include:

- Validate recommendation scoring with career development professionals.
- Conduct broader student usability testing.
- Improve recommendation calculation performance.
- Expand Canadian occupational and labour market evidence.
- Improve incomplete occupational evidence handling.
- Introduce automated regression and integration tests.
- Add per-user API rate limiting and usage monitoring.
- Strengthen privacy consent enforcement and account data management.
- Review production database permissions.
- Improve accessibility through formal accessibility testing.
- Validate the complete developer handoff in a separate environment.
- Explore partnerships with educational institutions and career development organizations.

---

## 19. Developer Handoff Checklist

Before deploying a new instance:

- [ ] Clone the repository.
- [ ] Install dependencies.
- [ ] Create a Supabase project.
- [ ] Configure all required environment variables.
- [ ] Execute the database schema.
- [ ] Execute the reference data seed script.
- [ ] Configure authentication providers and redirect URLs.
- [ ] Import the O*NET occupational catalogue.
- [ ] Verify database tables and RLS policies.
- [ ] Create synthetic test accounts.
- [ ] Test profile persistence and account isolation.
- [ ] Test all protected API endpoints.
- [ ] Test Maya and AI career development plans.
- [ ] Test saved careers, comparisons, notes and scenarios.
- [ ] Verify mobile responsiveness.
- [ ] Create a successful production build.
- [ ] Deploy through Vercel.
- [ ] Verify that private credentials are not exposed.
- [ ] Configure a custom domain if required.

---

## 20. Data Sources and Acknowledgements

Occupational evidence is retrieved from O*NET Web Services.

- O*NET: https://www.onetcenter.org/
- O*NET Web Services: https://services.onetcenter.org/

Future developers should review applicable O*NET data licensing, attribution and API usage requirements before redistributing occupational data or expanding the application commercially.

AI-assisted career guidance is generated using Google Gemini.

The application was developed iteratively using course learning, client feedback, user testing and AI-assisted software development.

---

## Developer

**Haley Crews**

Mount Royal University

ENTR 3360 — Fall 2026

Career Exploration Sandbox

Version 0.1.0
