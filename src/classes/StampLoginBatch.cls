/*
    Developer: Colby Flye @ Omnivodigital
    Purpose: Searches for Portal User and stamps their contact record with the LastLoginDate
*/
global without sharing class StampLoginBatch implements Database.Batchable<sObject>{
    global Database.Querylocator start(Database.BatchableContext bc){
        String query = 'SELECT Id, Name, UserType, IsPortalEnabled, IsActive, LastLoginDate, ContactId, CreatedDate FROM User WHERE IsPortalEnabled = TRUE AND IsActive = TRUE AND ContactId != null' + (Test.isRunningTest()?' LIMIT 200':'');
        System.debug('>>>> start ' + query);
        return Database.getQuerylocator(query);
    } 

    global void execute(Database.BatchableContext bc, List<User> userList){
        System.debug('>>>> execute ' + userList.size());
        Set<Id> ContactsIds = new Set<Id>();
        Map<Id, User> ContactIdToUserMap = new Map<Id, User>();
        for(User u : userList){
            ContactsIds.add(u.ContactId);
            ContactIdToUserMap.put(u.ContactId, u);
        }
        List<Contact> portalContacts = [SELECT Id, Last_Login_Date__c, Portal_User_Created_Date__c FROM Contact WHERE Id IN: ContactsIds];
        List<Contact> updateContacts = new List<Contact>();
        for(Contact c : portalContacts){
            if(ContactIdToUserMap.containsKey(c.Id)){
                User thisUser = ContactIdToUserMap.get(c.Id);
                c.Portal_User_Created_Date__c = thisUser.CreatedDate;
                c.Last_Login_Date__c = thisUser.LastLoginDate;
                updateContacts.add(c);
            }
        }
        if(!updateContacts.isEmpty()){
            update updateContacts;
        }
    
    }
    global void finish(Database.BatchableContext bc){
        AsyncApexJob job = [SELECT Id, Status FROM AsyncApexJob WHERE Id = :bc.getJobId()]; 
        System.debug('>>>> finish ' + job.Status);
    }
}