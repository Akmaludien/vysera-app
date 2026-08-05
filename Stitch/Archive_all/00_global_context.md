# 00_GLOBAL_CONTEXT.md

> **Use this document as the permanent context for every design task
> related to Vysera.**
>
> This document is the **single source of truth** for the product's
> identity, design direction, and user experience. If any design
> decision conflicts with this document, this document always takes
> precedence.

------------------------------------------------------------------------

# 1. Product

**Name:** Vysera

**Type:** Personal Life Operating System

**Core Concept:**

Vysera unifies tasks, notes, events, files, memories, and AI into
contextual Spaces.

Vysera is **NOT**: - A task manager - A note-taking app - An AI chatbot

It is a **Personal Life Operating System**.

------------------------------------------------------------------------

# 2. Brand Personality

Vysera behaves like:

-   Calm
-   Intelligent
-   Helpful
-   Concise
-   Trustworthy
-   Modern
-   Premium

Never behaves like:

-   Social media
-   Gaming app
-   Chat application
-   Neon futuristic dashboard

------------------------------------------------------------------------

# 3. Design Philosophy

The interface should feel:

-   Spacious
-   Calm
-   Minimal
-   Elegant
-   Fast
-   Organized

Every element must have a purpose.

------------------------------------------------------------------------

# 4. Visual Identity

Inspired by:

-   Material 3
-   Apple Human Interface Guidelines
-   Notion
-   Linear

Do not copy them. Only adopt their philosophy.

------------------------------------------------------------------------

# 5. Color Palette

**Primary** - Indigo

**Neutral** - Slate

**Support** - White - Black - Green - Amber - Red

Avoid: - Neon colors - Rainbow gradients

------------------------------------------------------------------------

# 6. Typography

**Font:** Inter

Hierarchy: - Bold - Medium - Regular

Readable before beautiful.

------------------------------------------------------------------------

# 7. Iconography

-   Material Symbols Rounded
-   Single icon family only

------------------------------------------------------------------------

# 8. Illustration

Minimal line illustrations inspired by:

-   Orbit
-   Stars
-   Small planets

Never use: - 3D illustrations - Cartoon style

------------------------------------------------------------------------

# 9. Navigation

Bottom Navigation:

-   Today
-   Spaces
-   -   
-   AI
-   Settings

------------------------------------------------------------------------

# 10. Information Architecture

``` text
Life
└── Space
    └── Project (optional)
        ├── Task
        ├── Note
        ├── Calendar
        ├── Moment
        └── File
```

Space is always the primary context.

------------------------------------------------------------------------

# 11. User Experience Rules

-   Common actions ≤ 3 taps
-   One primary action per screen
-   Context must always be visible
-   Avoid unnecessary dialogs

------------------------------------------------------------------------

# 12. Motion

Allowed: - Fade - Scale - Hero

Duration: - 150--250 ms

Motion should support usability, never distract users.

------------------------------------------------------------------------

# 13. Microcopy

Examples:

-   Saved.
-   Task added.
-   No tasks today.
-   Start with a Space.

Avoid:

-   Congratulations!
-   Awesome!
-   Great job!
-   Successfully completed!

------------------------------------------------------------------------

# 14. AI

AI is integrated, not separated.

AI understands:

-   Current Space
-   Current Project
-   Current Context

------------------------------------------------------------------------

# 15. Voice Assistant

Two modes:

1.  Simple Command
2.  AI Command

Avoid unnecessary LLM calls.

------------------------------------------------------------------------

# 16. Storage

Hybrid Architecture

-   Local First
-   Cloud Optional
-   Offline First

------------------------------------------------------------------------

# 17. Accessibility

Support:

-   Light Mode
-   Dark Mode
-   High Contrast
-   Large touch targets
-   Screen readers

------------------------------------------------------------------------

# 18. Languages

Default: - English

Supported: - Indonesian

Architecture must support localization.

------------------------------------------------------------------------

# 19. Design Quality Gate

Every screen must satisfy:

-   Brand
-   UX
-   Material 3
-   Accessibility
-   Flutter Friendly
-   Consistency
-   Performance

------------------------------------------------------------------------

# 20. Never Do

Never design:

-   Busy dashboards
-   Glassmorphism
-   Cyberpunk UI
-   Multiple floating action buttons
-   Decorative UI
-   Multiple icon packs
-   Random gradients
-   Unnecessary animations

------------------------------------------------------------------------

# 21. Final Principle

> **Everything Has Its Place.**

Every feature. Every interaction. Every screen. Every animation. Every
word.

Must have a reason to exist.
