@IsTest
private class CaseSlaServiceTest {
    @IsTest
    static void assignsDeadlinesOnInsert() {
        Case highCase = new Case(
            Subject = 'SLA test - high priority',
            Status = 'New',
            Origin = 'Web',
            Priority = 'High'
        );

        Test.startTest();
        insert highCase;
        Test.stopTest();

        Case saved = [
            SELECT First_Response_Due__c, Resolution_Due__c
            FROM Case WHERE Id = :highCase.Id
        ];
        System.assertNotEquals(null, saved.First_Response_Due__c);
        System.assertNotEquals(null, saved.Resolution_Due__c);
        System.assert(saved.Resolution_Due__c >= saved.First_Response_Due__c);
    }

    @IsTest
    static void priorityChangeRecalculatesTargets() {
        Case testCase = new Case(
            Subject = 'SLA test - priority change',
            Status = 'New',
            Origin = 'Web',
            Priority = 'High'
        );
        insert testCase;

        Datetime originalResolutionDue = [
            SELECT Resolution_Due__c FROM Case WHERE Id = :testCase.Id
        ].Resolution_Due__c;

        testCase.Priority = 'Low';
        update testCase;

        Datetime updatedResolutionDue = [
            SELECT Resolution_Due__c FROM Case WHERE Id = :testCase.Id
        ].Resolution_Due__c;

        System.assertNotEquals(null, updatedResolutionDue);
        System.assert(updatedResolutionDue > originalResolutionDue,
            'The Low priority policy should have a later target than High.');
    }

    @IsTest
    static void subjectOnlyUpdateDoesNotResetDeadlines() {
        Case testCase = new Case(
            Subject = 'SLA test - unrelated update',
            Status = 'New',
            Origin = 'Web',
            Priority = 'Medium'
        );
        insert testCase;

        Case original = [
            SELECT First_Response_Due__c, Resolution_Due__c
            FROM Case WHERE Id = :testCase.Id
        ];

        testCase.Subject = 'Updated subject only';
        update testCase;

        Case updated = [
            SELECT First_Response_Due__c, Resolution_Due__c
            FROM Case WHERE Id = :testCase.Id
        ];

        System.assertEquals(original.First_Response_Due__c, updated.First_Response_Due__c);
        System.assertEquals(original.Resolution_Due__c, updated.Resolution_Due__c);
    }

    @IsTest
    static void dashboardReturnsSummary() {
        Test.startTest();
        CaseSlaDashboardController.DashboardSummary summary =
            CaseSlaDashboardController.getDashboard();
        Test.stopTest();

        System.assertNotEquals(null, summary);
        System.assertNotEquals(null, summary.openCases);
        System.assertNotEquals(null, summary.overdueCases);
        System.assertNotEquals(null, summary.dueSoonCases);
        System.assertNotEquals(null, summary.attentionCases);
    }
}