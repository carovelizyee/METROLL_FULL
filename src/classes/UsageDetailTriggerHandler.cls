/**
 * Created by cveli on 8/3/2023.
 */

public with sharing class UsageDetailTriggerHandler {
    public static void calculateRollups(List<Usage_Detail__c> usageDetails, Map<Id, Usage_Detail__c> oldUsageDetails) {

        List<id> bliIds = new List<Id>();
        List<id> coilUsageIds = new List<Id>();

        for(Usage_Detail__c usageDetail: usageDetails){
            if(Trigger.isUpdate && usageDetail.Quantity__c != oldUsageDetails.get(usageDetail.Id).Quantity__c){
                bliIds.add(usageDetail.Bundle_Line_Item__c);
                coilUsageIds.add(usageDetail.Coil_Usage__c);
            }
            if(Trigger.isInsert){
                bliIds.add(usageDetail.Bundle_Line_Item__c);
                coilUsageIds.add(usageDetail.Coil_Usage__c);
            }
        }

        System.debug(bliIds);
        System.debug(coilUsageIds);
        Datetime createddate =  (DateTime)JSON.deserialize('"' +label.Usage_Detail_Date + '"', DateTime.class);
        system.debug(createddate);
        AggregateResult[] results = [SELECT Bundle_Line_Item__c, sum(Quantity__c)
                                        from Usage_Detail__c
                                        where  Bundle_Line_Item__c = :bliIds
                                        and Bundle_Line_Item__r.CreatedDate > :createddate
                                        GROUP BY Bundle_Line_Item__c];

        system.debug(results);
        List<Bundle_Line_Item__c> bliToUpdate = new List<Bundle_Line_Item__c>();
        for(AggregateResult result: results ){
            Bundle_Line_Item__c bli = new Bundle_Line_Item__c();
            bli.id = (string)result.get('Bundle_Line_Item__c');
            bli.Quantity__c = (decimal)result.get('expr0');
            bliToUpdate.add(bli);
        }

        update bliToUpdate;

        /*
        Caro/Jason Note: Linear Feet is overwriting with this rollup from Usage_Detail__c
        Ticket: https://omnivo.teamwork.com/app/tasks/35457608

        results = [SELECT Coil_Usage__c, sum(LinearFeet_Used__c)
                    from Usage_Detail__c
                    where  Coil_Usage__c = :coilUsageIds
                    and Coil_Usage__r.CreatedDate > :createddate
                    GROUP BY Coil_Usage__c];

        system.debug('coil usages to update');
        system.debug(results);

        List<Coil_Usage__c> coilUsagesToUpdate = new List<Coil_Usage__c>();
        for(AggregateResult result: results ){
            Coil_Usage__c coilUsage = new Coil_Usage__c();
            coilUsage.id = (string)result.get('Coil_Usage__c');
            coilUsage.Linear_Feet_Used__c = math.ceil((decimal)result.get('expr0'));
            coilUsagesToUpdate.add( coilUsage );

        }

        update coilUsagesToUpdate;
        */

    }

}