//This Class tries to consolidate repeating SOQL queries in other classes 
//so that only one query is fired
//NOTE: this class is without sharing and used mostly for trigger helpers 
//so keep security considerations in mind
public without sharing class QueryHelper {

    //Org Wide Email address query helper section
    private static Map<String, OrgWideEmailAddress> orgWideEmailAddressesMap;
    
    // Static method to retrieve OrgWideEmailAddress by Email Address
    public static OrgWideEmailAddress getOrgWideEmailAddressByEmail(String emailAddress) {
        if(orgWideEmailAddressesMap == null) {
            populateOrgWideEmailAddressesMap();
        }
        
        return orgWideEmailAddressesMap.get(emailAddress.toLowerCase());
    }

    // Method to populate the OrgWideEmailAddress map
    private static void populateOrgWideEmailAddressesMap() {
        orgWideEmailAddressesMap = new Map<String, OrgWideEmailAddress>();
        List<OrgWideEmailAddress> orgWideEmailAddresses = [SELECT Id, Address FROM OrgWideEmailAddress];
        for(OrgWideEmailAddress owa : orgWideEmailAddresses) {
            orgWideEmailAddressesMap.put(owa.Address.toLowerCase(), owa);
        }
    }

	//end Org Wide Email address query helper section	   
	    
    //Email Templates query helper section
    private static Map<String, EmailTemplate> emailTemplatesMap;
    
    // Static method to retrieve Email templates by Name
    public static EmailTemplate getEmailTemplateByName(String emailTemplateName) {
        if(emailTemplatesMap == null) {
            populateEmailTemplatesMap();
        }
        
        return emailTemplatesMap.get(emailTemplateName.toLowerCase());
    }

    // Method to populate the OrgWideEmailAddress map
    private static void populateEmailTemplatesMap() {
        emailTemplatesMap = new Map<String, EmailTemplate>();
        List<EmailTemplate> emailTemplates = [SELECT Id,Name FROM EmailTemplate LIMIT 10000];
        for(EmailTemplate emt : emailTemplates) {
            emailTemplatesMap.put(emt.Name.toLowerCase(), emt);
        }
    }    
    
	//end Email Templates query helper section
	    
    //Profiles query helper section
    private static Map<Id, Profile> profilesbyIdMap;
    
    // Static method to retrieve Profiles by Id
    public static Profile getProfileById(Id profileId) {
        if(profilesbyIdMap == null) {
            populateProfilesbyIdMap();
        }
        
        return profilesbyIdMap.get(profileId);
    }

    // Method to populate the profilesbyIdMap map
    private static void populateProfilesbyIdMap() {
        profilesbyIdMap = new Map<Id, Profile>();
        List<Profile> profilesList = [SELECT Id,Name FROM Profile LIMIT 1000];
        for(Profile prof : profilesList) {
            profilesbyIdMap.put(prof.Id, prof);
        }
    }    
    
	//end Profiles query helper section
	
    //Users query helper section    
	private static map<Id, User> portalUsersByContactIdMap;
    
    // Static method to retrieve List of Users by IdSet
    public static List<User> getPortalUserListByContactIdSet(Set<Id> contactIdSet) {
        if(portalUsersByContactIdMap == null) {
            populatePortalUserByContactIdMap(contactIdSet);
        }
        
        return portalUsersByContactIdMap.values();
    }

    // Method to populate the portalUsersByContactIdMap map
    private static void populatePortalUserByContactIdMap(Set<Id> contactIdSet) {
        portalUsersByContactIdMap = new Map<Id, User>();
        List<User> userList = [SELECT Id, Name, ContactId FROM User WHERE ContactId IN :contactIdSet AND IsPortalEnabled = true AND IsActive = TRUE LIMIT 50000];
        for(User theUser : UserList) {
            portalUsersByContactIdMap.put(theUser.ContactId, theUser);
        }
    }    
    
    
}