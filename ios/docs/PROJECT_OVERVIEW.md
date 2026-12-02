# Project overview

## Purpose

Classroom Student Attendance & Participation Log is an iOS application for educators to manage a local student roster, record attendance history, keep student-linked observations, and review attendance analytics.

## Problem statement

Attendance, learning progress, and classroom observations are often recorded in separate places. This project brings those tasks into one mobile workflow so an educator can review a student's profile and related records together.

## Objectives

- Maintain student identity and enrollment details.
- Save one attendance status per student per calendar day while retaining past records.
- Associate notes with the correct student and a supported category.
- Summarize attendance consistently across the dashboard and reports.
- Keep records on-device using SwiftData.
- Provide a usable dark-themed SwiftUI experience.

## Current scope

Implemented workflows include a local prototype login, dashboard, student roster and profile, attendance entry and history, participation notes, reports with charts and PDF generation, and settings. The app has no server, educator account model, cloud synchronization, or production authorization system.

## Supported environment

The Xcode project specifies an iOS 17.0 deployment target, Swift 5 language mode, Xcode 16 project metadata, and iPhone/iPad device families. Xcode and macOS are required to compile, sign, run, and test the native application. The current workspace is Windows-based, so those operations have not been verified here.

## Data and privacy boundary

Students, attendance records, and notes are stored in the app's local SwiftData container. The application does not send those records to an application server. Educator display name and biometric preference are local `UserDefaults` settings. The login credentials are prototype constants and must not be used as a production identity system.

## Project links

- [README](../README.md)
- [Architecture](ARCHITECTURE.md)
- [Database design](DATABASE_DESIGN.md)
- [Feature reference](FEATURES.md)
- [Testing report](TESTING_REPORT.md)
- [User guide](USER_GUIDE.md)
- [Final project report](FINAL_PROJECT_REPORT.md)
