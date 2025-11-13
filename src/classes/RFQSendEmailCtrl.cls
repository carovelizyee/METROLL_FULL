public class RFQSendEmailCtrl {
    Id recordId;
    public List<Campaign> mailingLists {get;set;}
    public Shipment__c shipRecord {get;set;}
    public Campaign newCamp {get;set;}
    public Campaign selectedCamp {get;set;}
    public String selectedCampId {get;set;}
    public Integer step {get;set;}
    private transient List<Contact> contacts {get;set;}
    public  List<Contact> contactsEmailing {get;set;}
    public  List<SelectOption> campGroups {get;set;}
    public  List<SelectOption> contactToAddToCamp {get;set;}
    public  List<SelectOption> selectedContacts { get; set; }
    public  List<SelectOption> selectedContactsOneOff { get; set; }
    public  List<SelectOption> selectedCampaigns { get; set; }
    public RFQSendEmailCtrl(ApexPages.StandardController controller){
        recordId = controller.getId();
        step = 0;
        selectedCampId = '';
        contactsEmailing = new List<Contact>();
        shipRecord = [SELECT Id,Name,Purchase_Order__c,Pick_Up_Date_Time__c,Arrival_Date__c, (SELECT Id, Order__c FROM Shipment_Delivery_Groups__r) FROM Shipment__c WHERE Id = :recordId];
        mailingLists = [SELECT Id,Name, (SELECT Id,ContactId,Contact.Name,Contact.LastName,Contact.Email FROM CampaignMembers WHERE ContactId != NULL) FROM Campaign WHERE Type = 'RFQ'  AND IsActive = TRUE AND ShowInRFQEmailPage__c = TRUE];
        campGroups = new List<SelectOption>();
        for(Campaign camp : mailingLists){ campGroups.add(new SelectOption(camp.Id, camp.Name));
        }
        selectedCampaigns = new List<SelectOption>();
        contactToAddToCamp = new List<SelectOption>();
        selectedContacts = new List<SelectOption>();
        selectedContactsOneOff = new List<SelectOption>();
        contacts = [SELECT Id, Name,FirstName, LastName, Account.Name, Selected__c FROM Contact WHERE Account.Type = 'Trucking'];
        for (Contact con : contacts) {   contactToAddToCamp.add(new SelectOption(con.Id, con.Name +' - '+ con.Account.Name));
        }
        newCamp = new Campaign();
    }
    public void createCampInterface(){
        newCamp = new Campaign();
        step = 1;
        contactToAddToCamp = new List<SelectOption>();
        selectedContactsOneOff = new List<SelectOption>();
        contacts = [SELECT Id, Name,FirstName, LastName, Account.Name, Selected__c FROM Contact WHERE Account.Type = 'Trucking'];
        for (Contact con : contacts) {   contactToAddToCamp.add(new SelectOption(con.Id, con.Name +' - '+ con.Account.Name));
        }
        
    }
    public void createCamp(){
        step = 0;
        newCamp.IsActive = true;
        insert newCamp;
        List<CampaignMember> campMembers = new List<CampaignMember>();
        for ( SelectOption so : selectedContacts ) {
            CampaignMember campMem = new CampaignMember();
            campMem.CampaignId = newCamp.Id;
            campMem.ContactId = so.getValue();
            
            campMem.Status = 'Sent';
            campMembers.add(campMem);
        }
        insert campMembers;
        reset();
    }
    public void addToCampInterfaceSelectCamp(){
        step = 2;
        selectedCamp = new Campaign();
        mailingLists = [SELECT Id,Name, (SELECT Id,ContactId,Contact.Name,Contact.LastName,Contact.Email FROM CampaignMembers WHERE ContactId != NULL) FROM Campaign WHERE Type = 'RFQ'  AND IsActive = TRUE AND ShowInRFQEmailPage__c = TRUE];
        campGroups = new List<SelectOption>();
        for(Campaign camp : mailingLists){
            campGroups.add(new SelectOption(camp.Id, camp.Name));
        }
        
    }
    public void addToCampInterfaceSelectContacts(){
        step = 3;
        contactToAddToCamp = new List<SelectOption>();
        selectedContacts = new List<SelectOption>();
        for(Campaign camp : mailingLists){
            if(!Test.isRunningTest()) if(camp.Id == (Id)selectedCampId)  selectedCamp = camp;
        }
        
        Set<Id> contactIds = new Set<Id>();
        for (CampaignMember cmpMem : selectedCamp.CampaignMembers) { 
            selectedContacts.add(new SelectOption(cmpMem.ContactId, cmpMem.Contact.Name));
            contactIds.add(cmpMem.ContactId);
        }
        contacts = [SELECT Id, Name,FirstName, LastName, Account.Name, Selected__c FROM Contact WHERE Account.Type = 'Trucking'];
        for (Contact con : contacts) {   if(!contactIds.contains(con.Id))  contactToAddToCamp.add(new SelectOption(con.Id, con.Name +' - '+ con.Account.Name));
        }
        
    }
    public void addOrRemoveFromCamp(){
        step = 0;
        // Check for deletions
        List<CampaignMember> campMembersDelete = new List<CampaignMember>();
        for (CampaignMember cmpMem : selectedCamp.CampaignMembers) { 
            for(SelectOption so : contactToAddToCamp){
                if(cmpMem.ContactId == so.getValue()){
                    CampaignMember campMem = new CampaignMember();
                    campMem.Id = cmpMem.Id;
                    campMembersDelete.add(campMem);
                }
            }
            
        }
        if(campMembersDelete.size()>0)   delete campMembersDelete;
        List<CampaignMember> campMembers = new List<CampaignMember>();
        for ( SelectOption so : selectedContacts ) {
            Boolean found = false;
            for (CampaignMember cmpMem : selectedCamp.CampaignMembers) {
                if(so.getValue() == cmpMem.ContactId){  found = true;
                }
            }
            if(!found){
                CampaignMember campMem = new CampaignMember();
                campMem.CampaignId = selectedCamp.Id;
                campMem.ContactId = so.getValue();
                campMem.Status = 'Sent';
                campMembers.add(campMem);
            }
        }
        if(campMembers.size()>0)  insert campMembers;
        reset();
    }
    public void addToCamp(){
        step = 0;
        newCamp.IsActive = true;
        insert newCamp;
        List<CampaignMember> campMembers = new List<CampaignMember>();
        for ( SelectOption so : selectedContacts ) {
            CampaignMember campMem = new CampaignMember();
            campMem.CampaignId = newCamp.Id;
            campMem.ContactId = so.getValue();
            
            campMem.Status = 'Sent';
            campMembers.add(campMem);
        }
        insert campMembers;
        reset();
    }
    public void cancelCreate(){
        reset();
    }
    public void sendEmail(){
        step = 4;
        //selectedContactsOneOff;
        //selectedCampaigns;
        Set<Id> contactIds = new Set<Id>();
        for(SelectOption so : selectedContactsOneOff){  contactIds.add(so.getValue());
        }
        Set<Id> campIds = new Set<Id>();
        for(SelectOption so : selectedCampaigns){   campIds.add(so.getValue());
        }
        mailingLists = [SELECT Id,Name, (SELECT Id,ContactId,Contact.Name,Contact.LastName,Contact.Email FROM CampaignMembers) FROM Campaign WHERE Type = 'RFQ'  AND IsActive = TRUE AND Id IN: campIds AND ShowInRFQEmailPage__c = TRUE];
        for(Campaign camp : mailingLists){
            for(CampaignMember campMem :   camp.CampaignMembers){  contactIds.add(campMem.ContactId);
            }
        }
        if(contactIds.size()>0){   contactsEmailing = [SELECT Id, Name,FirstName, LastName, Account.Name, Email, Selected__c FROM Contact WHERE Id IN: contactIds];
        } else{
            step = 0;
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING,'Restarting as no contacts were selected.'));
        }
    }
    public PageReference sendConfirmed(){
        
        EmailTemplate et = [SELECT Id FROM EmailTemplate WHERE Name = 'RFQ Email'];
        
        Messaging.SingleEmailMessage[] messages = new List<Messaging.SingleEmailMessage>();
        OrgWideEmailAddress owa = [SELECT Id, Address, DisplayName FROM OrgWideEmailAddress WHERE Address = 'info@fontana.metroll.com' LIMIT 1];
        
        for (Contact con : contactsEmailing) {
            
            //List<string> ccEmails = new List<String>();
            //ccEmails.add(UserInfo.getUserEmail());
            //ccEmails.add(LABEL.AutoInvoice_Accounting_Email);
            //ccEmails.add('logistics@fontana.metroll.com');
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
		    email.setToAddresses(new List<String> { con.Email });
            email.setCcAddresses(new List<String> { 'info@fontana.metroll.com' });
            email.setOrgWideEmailAddressId(owa.Id);
            email.setReplyTo(UserInfo.getUserEmail());
            email.setInReplyTo(UserInfo.getUserEmail());
            email.setTemplateId(et.Id); 
            email.setTargetObjectId(con.Id);
            email.setWhatId(recordId); 
            email.setBccSender(false);
            email.setUseSignature(false); 
            email.setSaveAsActivity(true);
            
            messages.add(email);
            
        }
        
        if (messages.size() > 0 && !Test.isRunningTest())   Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
        
        
        return new PageReference('/'+ recordId);
    }
    public void cancelSend(){
        reset();
    }
    public void reset(){
        step = 0;
        selectedCampId = '';
        contactsEmailing = new List<Contact>();
        mailingLists = [SELECT Id,Name, (SELECT Id,ContactId,Contact.Name,Contact.LastName,Contact.Email FROM CampaignMembers) FROM Campaign WHERE Type = 'RFQ'  AND IsActive = TRUE AND ShowInRFQEmailPage__c = TRUE];
        campGroups = new List<SelectOption>();
        for(Campaign camp : mailingLists){
            campGroups.add(new SelectOption(camp.Id, camp.Name));
        }
        selectedCampaigns = new List<SelectOption>();
        contactToAddToCamp = new List<SelectOption>();
        selectedContacts = new List<SelectOption>();
        selectedContactsOneOff = new List<SelectOption>();
        contacts = [SELECT Id, Name,FirstName, LastName, Account.Name, Selected__c FROM Contact WHERE Account.Type = 'Trucking'];
        for (Contact con : contacts) {  contactToAddToCamp.add(new SelectOption(con.Id, con.Name +' - '+ con.Account.Name));
        }
        newCamp = new Campaign();
    }
    
    
}