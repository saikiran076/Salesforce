trigger CaseSlaTrigger on Case (before insert, before update) {
    CaseSlaService.apply(
        Trigger.new,
        Trigger.isUpdate ? Trigger.oldMap : null
    );
}