---
name: Pull Request
description: Submit a new feature, fix, or improvement
title: "[Type]: Brief description"
labels: []
body:
  - type: checkboxes
    id: checklist
    attributes:
      label: Pre-submission Checklist
      description: Ensure all items are checked before submitting
      options:
        - label: I have run `flutter analyze` locally and fixed all errors
          required: true
        - label: I have run `flutter test` and all tests pass
          required: true
        - label: I have run `dart format --set-exit-if-changed .` to format code
          required: true
        - label: My changes include tests for new functionality
          required: false
        - label: I have updated documentation if needed
          required: false

  - type: dropdown
    id: type
    attributes:
      label: Type of Change
      options:
        - feat: New feature
        - fix: Bug fix
        - refactor: Code refactoring
        - docs: Documentation update
        - chore: Maintenance / dependencies
        - style: Code style / formatting
        - perf: Performance improvement
      default: feat
    validations:
      required: true

  - type: textarea
    id: description
    attributes:
      label: Description
      description: What does this PR do? Why is this change needed?
      placeholder: |
        - Added QR code scanning for attendance
        - Fixed payment dialog validation
        - Updated community coming soon screen
    validations:
      required: true

  - type: textarea
    id: testing
    attributes:
      label: Testing Steps
      description: How can reviewers test this change?
      placeholder: |
        1. Login as teacher (ahmed.teacher@test.com / Test1234!)
        2. Go to Sessions tab
        3. Tap Scan QR button
        4. Scan student QR from another device/browser
        5. Verify payment dialog appears and attendance is recorded

  - type: textarea
    id: screenshots
    attributes:
      label: Screenshots / Recordings
      description: Add screenshots or Loom video for UI changes
      placeholder: Drag and drop images here

  - type: dropdown
    id: platforms
    attributes:
      label: Platforms Tested
      options:
        - Web (Chrome)
        - Android
        - iOS
        - Not tested yet
      default: Web (Chrome)

  - type: checkboxes
    id: breaking
    attributes:
      label: Breaking Changes
      options:
        - label: This PR contains breaking changes (API, DB schema, config)
          required: false
        - label: Migration guide included in description
          required: false