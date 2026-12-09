public with sharing class CaseSlaDashboardController {
    public class DashboardSummary {
        @AuraEnabled public Integer openCases { get; set; }
        @AuraEnabled public Integer overdueCases { get; set; }
        @AuraEnabled public Integer dueSoonCases { get; set; }
        @AuraEnabled public List<Case> attentionCases { get; set; }
    }

    @AuraEnabled(cacheable=true)
    public static DashboardSummary getDashboard() {
        Datetime nowValue = System.now();
        Datetime dueSoonLimit = nowValue.addHours(2);

        DashboardSummary summary = new DashboardSummary();
        summary.openCases = [
            SELECT COUNT()
            FROM Case
            WHERE IsClosed = false
        ];
        summary.overdueCases = [
            SELECT COUNT()
            FROM Case
            WHERE IsClosed = false
            AND Resolution_Due__c != null
            AND Resolution_Due__c < :nowValue
        ];
        summary.dueSoonCases = [
            SELECT COUNT()
            FROM Case
            WHERE IsClosed = false
            AND Resolution_Due__c >= :nowValue
            AND Resolution_Due__c <= :dueSoonLimit
        ];
        summary.attentionCases = [
            SELECT Id, CaseNumber, Subject, Priority, Status,
                   Owner.Name, First_Response_Due__c, Resolution_Due__c
            FROM Case
            WHERE IsClosed = false
            AND Resolution_Due__c != null
            ORDER BY Resolution_Due__c ASC
            LIMIT 10
        ];
        return summary;
    }
}