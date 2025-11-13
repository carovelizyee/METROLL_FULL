global class BatchUpdateTop100Contacts Implements Schedulable {
    
    public class ContactWrapper implements Comparable {
        public Contact con;
        public ContactWrapper(Contact con) {
            this.con = con;
        }
        public Integer compareTo(Object toCompare) {
            ContactWrapper cw = (ContactWrapper) toCompare;
            return con.Name.compareTo(cw.con.Name);
        }
    }
    
    global void execute(SchedulableContext BC) {
        List<Contact> top200Contacts = [SELECT Id, Name, Total_Amount__c FROM Contact ORDER BY Total_Amount__c DESC LIMIT 200];
        
        List<ContactWrapper> contactWrappers = new List<ContactWrapper>();
        for(Contact con : top200Contacts) {
            contactWrappers.add(new ContactWrapper(con));
        }
        
        contactWrappers.sort(); // Sorting using Comparable interface
        
        List<Contact> sortedTop200Contacts = new List<Contact>();
        for(ContactWrapper cw : contactWrappers) {
            sortedTop200Contacts.add(cw.con);
        }

        // Instead of using sublist method, we can manually do it using loop
        List<Contact> top100Contacts = new List<Contact>();
        Integer limitSet = Math.min(100, sortedTop200Contacts.size());
        for(Integer i = 0; i < limitSet; i++){
            top100Contacts.add(sortedTop200Contacts[i]);
        }
        
        Set<Id> top100ContactIds = new Set<Id>();
        for (Contact c : top100Contacts) {
            top100ContactIds.add(c.Id);
            c.Contact_is_Within_the_Top_100__c = true;
        }
        
        List<Contact> existingContactsWithinTop100 = [SELECT Id, Contact_is_Within_the_Top_100__c FROM Contact WHERE Contact_is_Within_the_Top_100__c = true];

        for (Contact contact : existingContactsWithinTop100) {
            if (!top100ContactIds.contains(contact.Id)) {
                contact.Contact_is_Within_the_Top_100__c = false;
                top100Contacts.add(contact);
            }
        }
        
        if (!top100Contacts.isEmpty()) {
            update top100Contacts;
        }
    }
}