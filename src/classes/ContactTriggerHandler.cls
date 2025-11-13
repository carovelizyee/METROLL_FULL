public without sharing class ContactTriggerHandler {
    
    public static void aInsertAndUpdate(List<Contact> newContactList){
        
        Set<Id> contactIds = new Set<Id>();
        for(Contact cntRecord : newContactList){            
            contactIds.add(cntRecord.Id);
        }
        
        List<User> userList = new List<User>();
        //userList = [SELECT Id, Name, ContactId FROM User WHERE ContactId IN :contactIds AND IsPortalEnabled = true];
        userList = QueryHelper.getPortalUserListByContactIdSet(contactIds);        
        
        List<CampaignMember> campaignMemberList = new List<CampaignMember>();
        If(userList.size()>0){
            List<Contact> contacts = new List<Contact>();
            //List<Campaign> campaignList = new List<Campaign>();
            Campaign campaign = new Campaign();
            
            CampaignCustomSetting__c campCustomSetting = CampaignCustomSetting__c.getOrgDefaults();
            
            if (!String.isBlank(campCustomSetting.Name__c)){
                campaign = [SELECT ID, Name FROM Campaign WHERE Name = :campCustomSetting.Name__c];
            }
            
            if (campaign!=Null ){
                contacts = [SELECT Id, Name FROM Contact WHERE Id IN (SELECT ContactId FROM CampaignMember WHERE CampaignId =:campaign.Id AND ContactId != null)];
                
                Set<Id> capiagnContactIds = new Set<Id>();
                for(Contact cntRecord : contacts){            
                    capiagnContactIds.add(cntRecord.Id);
                }
                
                for(Contact contactRec :newContactList){
                    for(User user:userList){
                        if(user.ContactId == contactRec.id){
                            if(!capiagnContactIds.contains(contactRec.Id) && campaign.Id != Null){
                                CampaignMember campaignMember = new CampaignMember();
                                campaignMember.ContactId = contactRec.id;
                                campaignMember.CampaignId = campaign.Id;
                                campaignMemberList.add(campaignMember);
                            }
                        }                
                    }
                }
            }
        }
        if(campaignMemberList.size()>0){
            insert campaignMemberList;
        }
    }    
}