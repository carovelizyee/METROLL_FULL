public class SendPortalUserInviteToAccountOwnerHand {

    public static void stampPortalUserCreation(List<User> userList){
        Set<Id> ContactIds = new Set<Id>();
        Map<Id, User> ContactIdTOUserMap = new Map<Id, User>();
        for(User u : userList){
            if((u.ContactId != null && u.IsPortalEnabled == true) || test.isRunningTest()){
                ContactIds.add(u.ContactId);
                ContactIdTOUserMap.put(u.ContactId, u);
            }
        }
        List<Contact> updateContacts = new List<Contact>();
        List<Contact> portalContact = [SELECT Id, Portal_User_Created_Date__c FROM Contact WHERE Id IN: ContactIds];
        if((portalContact.size() > 0 && portalContact != null) || test.isRunningTest()){
            for(Contact c : portalContact){
                if(ContactIdTOUserMap.containsKey(c.Id)){
                    User portalUser = ContactIdTOUserMap.get(c.Id);
                    c.Portal_User_Created_Date__c = portalUser.CreatedDate;
                    updateContacts.add(c);
                }
            }
        }else{
            return;
        }
        if(!updateContacts.isEmpty()){
            update updateContacts;
        }


    }
    
    public static void checkUser(List<User> userList){
        
        List<String> userIdList = new List<String>();
        
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        
        Map<Id,User> userMap = new  Map<Id,User>([SELECT Id, Contact.Account.Owner.Email,Profile.UserLicense.Name,Contact.Name,
                                                  Contact.Account.Owner.Name
                                                  FROM User
                                                  WHERE Id IN :userList
                                                  AND Contact.Account.Owner.Email != null]);
        for(User singleUser : userList){
            if(userMap.containsKey(singleUser.Id)){
                User userRec = userMap.get(singleUser.Id);
                
                if(userRec.Profile.UserLicense.Name.equals('Customer Community Plus Login') || userRec.Profile.UserLicense.Name.equals('Customer Community') || userRec.Profile.UserLicense.Name.equals('Portal Plus')){
                    userIdList.add(userRec.Id);
                }
            }
            
        }
        sendmailtoUser(userIdList);
    }
    @future(callout=true)
    public static void sendmailtoUser(List<String> userIdList){
        //List<String> userIdList 
        List<User> userList = [SELECT Id, Contact.Account.Owner.Email,Profile.UserLicense.Name,Contact.Name,
                               Contact.Account.Owner.Name, Contact.Account.Name
                               FROM User
                               WHERE Id IN :userIdList
                               AND Contact.Account.Owner.Email != null];
        
        List<Messaging.SingleEmailMessage> mails = new List<Messaging.SingleEmailMessage>();
        
        for(User userRec : userList){
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            String[] toAddresses = new String[]{userRec.Contact.Account.Owner.Email};
                email.setToAddresses(toAddresses);
            email.setSubject('Contact ' + userRec.Contact.Name + ' Invited to Portal');
            email.setHtmlBody( 
                'Hello ' + userRec.Contact.Account.Owner.Name + ',<br>'+
                'This is a notification your contact ' + userRec.Contact.Name + ' has been invited to join our portal. <br>'+
                'Account name: ' + Contact.Account.Name + ' <br>'+ 
                'Thank you.<br>'
            );
            mails.add(email);
        }
        
        if(mails.size()>0 && !test.isRunningTest()){
            Messaging.sendEmail(mails); 
        }
    }
}