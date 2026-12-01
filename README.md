
# Career Exploration Sandbox

## Project Overview

The Career Exploration Sandbox is an AI-powered career exploration application designed to help post-secondary students and recent graduates explore potential career paths based on their interests, skills, goals, and work preferences.

The application integrates O*NET occupational data with personalized recommendations and interactive exploration tools to support informed career exploration.

Developed as part of ENTR 3360 – How Technology Enables Innovation at Mount Royal University.

## Live Application

https://career-exploration-sandbox.vercel.app/

## Key Features

### Personalized Career Exploration
- Interactive onboarding questionnaire.
- Personalized student profiles.
- Career recommendations based on interests, skills, goals, and work preferences.
- Evaluation of all 1,016 occupations in the integrated O*NET catalogue.
- Career match explanations and occupational information.
- Career search and filtering.

### What-If Sandbox
- Interactive preference adjustments.
- Exploration of alternative career priorities.
- Updated career recommendations based on hypothetical changes.
- Ability to experiment without modifying the original student profile.

### Career Management
- Save careers for future exploration.
- Compare multiple career options.
- Add personal notes to saved careers.
- Access recently viewed careers and search history.
- Personalized dashboard.

### User Authentication and Data Storage
- Email and password authentication.
- Google sign-in.
- Email magic link authentication.
- Persistent user profiles and saved information.
- Supabase database integration and row-level security.

### Multi-Agent AI Career Planning

The application uses a three-agent AI workflow to generate personalized career development guidance:

1. Career Analyst: Reviews the student's profile and occupational evidence to identify relevant strengths and potential development areas.
2. Career Planner: Generates three personalized and achievable career development steps.
3. Quality Reviewer: Reviews the proposed steps for relevance, clarity, and unsupported claims.

The workflow includes structured output validation, execution limits, and a fallback planning mechanism.

## Technology Stack

- Next.js
- React
- TypeScript
- Supabase
- O*NET Web Services API
- Google Gemini API
- Lucide React
- Vercel

## Application Architecture

The application combines structured occupational data, algorithm-based career matching, and AI-generated career development guidance.

Occupational data is cached in Supabase to support full-catalogue evaluation and reduce repeated external API requests.

Career recommendations are calculated using student profile information and occupational evidence. AI is used to support personalized career development guidance.

## Testing

The application has undergone functional testing covering:

- User authentication.
- Onboarding and profile management.
- Career recommendation generation.
- Nine different student profile scenarios.
- Full-catalogue occupational evaluation.
- Career saving and comparison.
- What-If Sandbox functionality.
- Data persistence.
- Multi-agent AI workflow execution.
- Production deployment.

## Limitations and Future Development

Potential areas for future development include:

- Further investigation and validation of the career matching algorithm.
- Continued optimization of recommendation processing times.
- Expanded customization options.
- Additional user testing and feedback.
- Further accessibility and usability improvements.

Evaluating the complete occupational catalogue may increase processing time, particularly when recalculating recommendations in the What-If Sandbox.

## Developer

Haley Crews

Mount Royal University

ENTR 3360 – How Technology Enables Innovation

Fall 2026
