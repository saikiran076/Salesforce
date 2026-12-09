public with sharing class CaseSlaService {
    private static Map<String, Case_SLA_Policy__mdt> policiesByPriority;
    private static Boolean businessHoursLoaded = false;
    private static Id defaultBusinessHoursId;

    public static void apply(List<Case> incomingCases, Map<Id, Case> priorById) {
        if (incomingCases == null || incomingCases.isEmpty()) {
            return;
        }

        Map<String, Case_SLA_Policy__mdt> policies = loadPolicies();
        Id businessHoursId = getDefaultBusinessHoursId();
        Datetime calculationStart = System.now();

        for (Case currentCase : incomingCases) {
            Boolean isInsert = priorById == null || !priorById.containsKey(currentCase.Id);
            Boolean priorityChanged = !isInsert
                && priorById.get(currentCase.Id).Priority != currentCase.Priority;

            if (!isInsert && !priorityChanged) {
                continue;
            }

            Case_SLA_Policy__mdt policy = policies.get(currentCase.Priority);
            if (policy == null || !policy.Active__c) {
                currentCase.First_Response_Due__c = null;
                currentCase.Resolution_Due__c = null;
                continue;
            }

            currentCase.First_Response_Due__c = addBusinessMinutes(
                businessHoursId, calculationStart, policy.Response_Minutes__c
            );
            currentCase.Resolution_Due__c = addBusinessMinutes(
                businessHoursId, calculationStart, policy.Resolution_Minutes__c
            );
        }
    }

    private static Map<String, Case_SLA_Policy__mdt> loadPolicies() {
        if (policiesByPriority == null) {
            policiesByPriority = new Map<String, Case_SLA_Policy__mdt>();
            for (Case_SLA_Policy__mdt policy : Case_SLA_Policy__mdt.getAll().values()) {
                if (policy.Active__c && String.isNotBlank(policy.Priority__c)) {
                    policiesByPriority.put(policy.Priority__c, policy);
                }
            }
        }
        return policiesByPriority;
    }

    private static Id getDefaultBusinessHoursId() {
        if (!businessHoursLoaded) {
            List<BusinessHours> defaults = [
                SELECT Id
                FROM BusinessHours
                WHERE IsDefault = true
                LIMIT 1
            ];
            defaultBusinessHoursId = defaults.isEmpty() ? null : defaults[0].Id;
            businessHoursLoaded = true;
        }
        return defaultBusinessHoursId;
    }

    private static Datetime addBusinessMinutes(
        Id businessHoursId,
        Datetime startAt,
        Decimal minutes
    ) {
        Integer wholeMinutes = minutes == null ? 0 : minutes.intValue();
        if (wholeMinutes <= 0) {
            return startAt;
        }

        if (businessHoursId == null) {
            return startAt.addMinutes(wholeMinutes);
        }

        Long intervalMilliseconds = Long.valueOf(String.valueOf(wholeMinutes * 60000));
        return BusinessHours.add(businessHoursId, startAt, intervalMilliseconds);
    }
}