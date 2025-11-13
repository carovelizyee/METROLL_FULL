global without sharing class CheckLoginsBatch implements Database.Batchable<sObject> {
    global Database.QueryLocator start(Database.BatchableContext bc) {
        String query = 'SELECT Id, Name, UserType, IsPortalEnabled, IsActive, LastLoginDate, ContactId FROM User ' +
            'WHERE IsPortalEnabled = TRUE AND IsActive = TRUE AND (LastLoginDate < LAST_N_DAYS:46 OR (LastLoginDate = null AND CreatedDate < LAST_N_DAYS:46))' 
            + (Test.isRunningTest()?' LIMIT 200':' LIMIT 100');
        If(Test.isRunningTest()){query = 'SELECT Id, Name, UserType, IsPortalEnabled, IsActive, LastLoginDate, ContactId FROM User WHERE IsPortalEnabled = TRUE AND IsActive = TRUE';}
        System.debug('>>>> start ' + query);
        return Database.getQueryLocator(query);
    } 

    global void execute(Database.BatchableContext bc, List<User> userList) {
        System.debug('>>>> execute ' + userList.size());
        List<Contact> conupdate = new List<Contact>();
        Set<Id> contactIds = new Set<Id>();
        for(User u : userList) {
            contactIds.add(u.ContactId);
        }
        Map<Id, Contact> contactMap = new Map<Id, Contact>([SELECT Id, Name, Ignore_License_Removal_Until__c, Portal_User__c FROM Contact WHERE Id IN: contactIds]);
        for(User u : userList) {
            Contact con = contactMap.get(u.ContactId);
            if(con == null){continue;}
            if(con.Ignore_License_Removal_Until__c == null || con.Ignore_License_Removal_Until__c <= System.today()){
                u.IsActive = false;
                con.Portal_User__c = false;
                conupdate.add(con);
            }
        }

        // Update Contact records in current transaction
        if(conupdate.size() > 0) {
            update conupdate;
        }
        
        // Schedule a separate job to update User records in a separate transaction
        if(userList.size() > 0) {
            UserUpdateJob job = new UserUpdateJob(userList);
            System.enqueueJob(job);
        }
    }

    global void finish(Database.BatchableContext bc) {
        AsyncApexJob job = [SELECT Id, Status FROM AsyncApexJob WHERE Id = :bc.getJobId()]; 
        System.debug('>>>> finish ' + job.Status);
    }
    
    // Separate class to update User records in a separate transaction
    private class UserUpdateJob implements System.Queueable {
        private List<User> userList;
        
        public UserUpdateJob(List<User> userList) {
            this.userList = userList;
        }
        
        public void execute(System.QueueableContext context) {
            // Update User records in separate transaction
            if(userList.size() > 0) {
                update userList;
            }
        }
    }
}