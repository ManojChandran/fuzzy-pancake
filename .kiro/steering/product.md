---
inclusion: always
---

# Product

## Overview

A Flutter-based mobile todo application that lets users create, manage, and track personal tasks. The app targets Android and iOS, with secondary support for macOS, web, Windows, and Linux.

## Core Features

- Two tabs: **Today** (up to 10 open tasks) and **Upcoming** (everything else)
- Mark tasks as complete or incomplete
- Edit existing task titles
- Delete tasks individually (swipe or button)
- Timestamp on every task showing when it was created
- Progress bar showing completed vs total tasks
- Organize also breaks the task into subtasks: the AI proposes 2 to 6 steps, the user adjusts them, and the agreed list is saved on the task and shown in Task Details
- Stage reminders: a notification 30 minutes after a task enters Capture, Clarify or Organize, to push it to the next stage. Tapping it opens that AI step. It is cancelled when the stage changes or the task is finished or deleted

## GTD Lifecycle

Every task follows the Getting Things Done (GTD) five-stage lifecycle. Each task displays its current stage as a tappable colored chip; tapping advances it to the next stage.

| Stage | Color | Meaning |
|---|---|---|
| **Capture** | Blue-grey | Newly added, not yet processed |
| **Clarify** | Orange | Being defined — what is it and what needs to happen? |
| **Organize** | Blue | Assigned a place and priority |
| **Reflect** | Purple | Placed in the Eisenhower matrix (Do, Schedule, Delegate, Eliminate) and given a target date/time |
| **Engage** | Green | Actively being worked on |

Tasks start at Capture automatically. Only the AI moves a task forward. Every task goes through Clarify, Organize and Reflect to Engage, whatever quadrant Reflect picks. A task can be marked complete only in the Engage stage.

## Constraints

- Today holds at most 10 open tasks. Completed tasks do not count, so finishing one frees a slot. New tasks go to Scheduled once Today is full, and a Scheduled task can be moved to Today only when a slot is free
- All data is in-memory; there is no persistence layer yet
- No authentication, user accounts, or backend

## Target Users

Individual users who want a lightweight task tracker on their mobile device.

## Future Considerations

- Local persistence (e.g. shared_preferences or Hive)
- Task categories or priorities
- Due dates and reminders
- Dark mode support
