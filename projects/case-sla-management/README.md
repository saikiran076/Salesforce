# Case SLA Management Engine

A Service Cloud portfolio project that applies configurable first-response and resolution targets to Cases and gives support leads a compact SLA dashboard.

## Business problem
Support teams need consistent response and resolution targets. Hard-coded time limits become difficult to maintain across priority levels and operating schedules.

## Solution
- Custom Metadata Type `Case_SLA_Policy__mdt` stores response and resolution targets for High, Medium, and Low priority Cases.
- A bulk-safe before-save trigger delegates to `CaseSlaService`.
- Deadlines use the org's default Business Hours when available; otherwise the demo falls back to elapsed minutes.
- A priority change recalculates the deadlines. Unrelated Case edits do not reset them.
- `CaseSlaDashboardController` exposes open, overdue, and due-soon counts plus the next Cases requiring attention.
- `caseSlaDashboard` displays the metrics in Lightning Experience.

## Metadata included
- Case fields: `First_Response_Due__c`, `Resolution_Due__c`
- Custom Metadata Type: `Case_SLA_Policy__mdt`
- Sample policies:
  - High: 60 response minutes / 480 resolution minutes
  - Medium: 240 / 1,440
  - Low: 480 / 2,880
- Apex trigger, service, dashboard controller, and tests
- LWC dashboard

## Deploy
From the repository root:

```bash
sf project deploy start --manifest manifest/package.xml --target-org YOUR_ORG_ALIAS
sf apex run test --class-names CaseSlaServiceTest --target-org YOUR_ORG_ALIAS --result-format human
```

Or deploy the project source folder:

```bash
sf project deploy start --source-dir force-app --target-org YOUR_ORG_ALIAS
```

## Configure
1. Confirm the org has a default Business Hours record (Setup → Business Hours).
2. Review the sample Custom Metadata policy targets and adapt them to your support agreement.
3. Add the dashboard component to a Lightning App, Home, or Record page in Lightning App Builder.
4. Grant the intended support users access to the Apex classes and Case fields.
5. Review field-level security and record sharing before production use.

## Design notes
- Trigger logic is kept thin; business rules live in a service class.
- Custom Metadata makes the priority targets deployable and admin-maintainable.
- The service is bulk-safe and does not perform SOQL or DML inside record loops.
- Tests cover insert, priority-change recalculation, and no-reset behavior.

## Production considerations
This is a demonstration baseline, not a complete enterprise SLA product. Add milestone handling, pause/resume rules, holiday calendars, entitlement-specific policies, field-level security review, and monitoring to match a real org's service contract.