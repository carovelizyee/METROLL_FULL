public with sharing class CreateUnavailabilityController {
    @AuraEnabled
    public static Unavailability__c createUnavailability(Unavailability__c newUnavailRecord, String rtName) {
        try {
            Id rtId = Schema.SobjectType.Unavailability__c.getRecordTypeInfosByName().get(rtName).getRecordTypeId();
            newUnavailRecord.RecordTypeId = rtId;
            insert newUnavailRecord;
            return newUnavailRecord;
        } catch (Exception e) {
            throw new AuraHandledException(e.getMessage());
        }
    }

    @AuraEnabled
    public static String getRecordTypeIdByName(String rtName) {
        return Schema.SobjectType.Unavailability__c.getRecordTypeInfosByName().get(rtName).getRecordTypeId(); 
    }
}