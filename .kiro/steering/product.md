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
- Reflect asks whether someone else will do the task. If so, it asks only for the person's name, how to reach them (optional) and by when. The user decides all three. The app only stores them and shows them in Task Details: it never contacts the person, judges their readiness or tracks progress
- Stage reminders: a notification 30 minutes after a task enters Capture, Clarify or Organize, to push it to the next stage. Tapping it opens that AI step. It is cancelled when the stage changes or the task is finished or deleted

## GTD Lifecycle

Every task follows the Getting Things Done (GTD) lifecycle. Each task displays its current stage as a colored badge. The badge is display only: tapping it never changes the stage. Only the AI moves a task forward.

| Stage | Color | Meaning |
|---|---|---|
| **Capture** | Blue-grey | Newly added, not yet processed |
| **Clarify** | Orange | Being defined — what is it and what needs to happen? |
| **Organize** | Blue | Assigned a place and priority |
| **Reflect** | Purple | Placed in the Eisenhower matrix (Do, Schedule, Delegate, Eliminate) and given a target date/time |
| **Engage** | Green | The user's own task, actively being worked on |
| **Delegate** | Red outline | Handed to someone else. The app records who, how to reach them and by when, and nothing more |

Tasks start at Capture automatically. Every task goes through Clarify, Organize and Reflect. After Reflect it ends in one of two places: Engage when the user does it, or Delegate when someone else will. A task can be marked complete only in Engage or Delegate. Only tasks in Capture, Clarify and Organize get stage reminders.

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
