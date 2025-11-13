/**
 * Created by cveli on 5/8/2025.
 */

public with sharing class quotesOrdersUnifiedView {

    @AuraEnabled(Cacheable=true)
    public static List<User> getActiveUsers() {
        return [SELECT Id, Name FROM User WHERE IsActive = TRUE AND
        Profile.UserLicense.Name  = 'Salesforce' ORDER BY Name];
    }


    @AuraEnabled
    public static accountSummaryWrapper getAccountSummary(Date startDate, Date endDate, String userId, String dateView) {
        System.debug('getAccountSummary');
        System.debug(startDate);
        System.debug(endDate);
        System.debug(userId);
        System.debug(dateView);

        if (startDate == null || endDate == null || String.isBlank(userId) || String.isBlank(dateView)) {
            return null;
        }

        List<DateBoxHelper.DateBox> dateBoxes = DateBoxHelper.generateBoxes(dateView, startDate, endDate);
        accountSummaryWrapper wrapper = new accountSummaryWrapper();
        wrapper.dateBoxes = dateBoxes;
        List<accountSummary> summaries = new List<accountSummary>();

        List<Account> accounts = [ SELECT Id, Name, OwnerId,
                                    (SELECT Id,Name, Classification__c FROM Contacts WHERE Classification__c ='Buyer'),
                                    (SELECT Id, Name, Datetime_Order_Released__c, Grand_Total__c, Order_Contact__c, Order_Contact__r.Name
                                        FROM Orders
                                        WHERE Datetime_Order_Released__c >= :startDate AND Datetime_Order_Released__c < :endDate
                                        ORDER BY Datetime_Order_Released__c DESC),
                                    (SELECT Id, Name, Quote_Total__c, DateIsPresented__c, ContactId, Contact.Name
                                        FROM Quotes__r
                                        WHERE DateIsPresented__c >= :startDate AND DateIsPresented__c < :endDate
                                        ORDER BY DateIsPresented__c DESC)
                                    FROM Account
                                    WHERE OwnerId = :userId
                                    AND RecordType.Name = 'Customer'
                                    //AND Id = '001VJ00000ITAb7YAH'
                                    ORDER BY Name

                                    ];

        for (Account acc : accounts) {
            accountSummary summary = new accountSummary();
            summary.accountId = acc.Id;
            summary.accountUrl = '/lightning/r/Account/' + acc.Id + '/view';
            summary.accountName = acc.Name;
            summary.orders = new Map<String, Decimal>();
            summary.quotes = new Map<String, Decimal>();
            summary.ordersCount = new Map<String, Integer>();
            summary.quotesCount = new Map<String, Integer>();
            summary.quotesByContactByDateBox = new Map<String, Map<String, Decimal>>();
            summary.ordersByContactByDateBox = new Map<String, Map<String, Decimal>>();
            summary.contactNames = new Map<String, String>();

            for(Contact contact : acc.Contacts) {
                summary.contactNames.put(contact.Id, contact.Name);
            }
            // Initialize all date boxes
            for (DateBoxHelper.DateBox box : dateBoxes) {
                summary.orders.put(box.name, 0);
                summary.quotes.put(box.name, 0);
                summary.ordersCount.put(box.name, 0);
                summary.quotesCount.put(box.name, 0);
                summary.quotesByContactByDateBox.put(box.name, new Map<String, Decimal>());
                summary.ordersByContactByDateBox.put(box.name, new Map<String, Decimal>());
            }

            // Process Orders
            for (Order order : acc.Orders) {
                for (DateBoxHelper.DateBox box : dateBoxes) {
                    if (order.Datetime_Order_Released__c >= box.startDate && order.Datetime_Order_Released__c < box.endDate) {
                        summary.orders.put(box.name, summary.orders.get(box.name) + order.Grand_Total__c);
                        summary.ordersCount.put(box.name, summary.ordersCount.get(box.name) + 1);

                        if (order.Order_Contact__c != null) {
                            Map<String, Decimal> contactMap = summary.ordersByContactByDateBox.get(box.name);
                            if (!contactMap.containsKey(order.Order_Contact__r.Name)) {
                                contactMap.put(order.Order_Contact__r.Name, 0);
                            }
                            contactMap.put(order.Order_Contact__r.Name, contactMap.get(order.Order_Contact__r.Name) + order.Grand_Total__c);
                        }
                    }
                }
            }

            // Process Quotes
            for (Quote quote : acc.Quotes__r) {

                for (DateBoxHelper.DateBox box : dateBoxes) {
                    if (quote.DateIsPresented__c >= box.startDate && quote.DateIsPresented__c < box.endDate) {
                        summary.quotes.put(box.name, summary.quotes.get(box.name) + quote.Quote_Total__c);
                        summary.quotesCount.put(box.name, summary.quotesCount.get(box.name) + 1);
                        // Breakdown by contact
                        if (quote.ContactId != null) {
                            Map<String, Decimal> contactMap = summary.quotesByContactByDateBox.get(box.name);
                            /*if( !summary.contactNames.containsKey(quote.ContactId) ) {
                                summary.contactNames.put(quote.ContactId, quote.Contact.Name);
                            }*/
                            if (!contactMap.containsKey(quote.Contact.Name)) {
                                contactMap.put(quote.Contact.Name, 0);
                            }
                            contactMap.put(quote.Contact.Name, contactMap.get(quote.Contact.Name) + quote.Quote_Total__c);
                        }
                    }
                }

            }

            summary.createLists();
            summaries.add(summary);
        }

        for (DateBoxHelper.DateBox box : dateBoxes) {

            for (accountSummary summary : summaries) {
                box.totalQuotes += summary.quotes.get(box.name);
                box.totalOrders += summary.orders.get(box.name);
                box.totalQuotesCount += summary.quotesCount.get(box.name);
                box.totalOrdersCount += summary.ordersCount.get(box.name);
            }
        }

        wrapper.accountSummaries = summaries;
        return wrapper;
    }



    public class accountSummaryWrapper {
        @AuraEnabled
        public List<DateBoxHelper.DateBox> dateBoxes { get; set; }
        @AuraEnabled
        public List<accountSummary> accountSummaries { get; set; }
    }
    public class accountSummary {
        @AuraEnabled
        public String accountId { get; set; }
        @AuraEnabled
        public String accountUrl { get; set; }
        @AuraEnabled
        public String accountName { get; set; }
        @AuraEnabled
        public Map<String, Decimal> orders { get; set; }
        @AuraEnabled
        public Map<String, Decimal> quotes { get; set; }
        @AuraEnabled
        public Map<String, Integer> ordersCount { get; set; }
        @AuraEnabled
        public Map<String, Integer> quotesCount { get; set; }

        @AuraEnabled
        public List<Decimal> orderList { get; set; }
        @AuraEnabled
        public List<Decimal> quoteList { get; set; }

        @AuraEnabled
        public List<Decimal> orderCountList { get; set; }
        @AuraEnabled
        public List<Decimal> quoteCountList { get; set; }
        @AuraEnabled
        public Map<String, Map<String, Decimal>> ordersByContactByDateBox { get; set; }
        @AuraEnabled
        public Map<String, Map<String, Decimal>> quotesByContactByDateBox { get; set; }
        @AuraEnabled
        public Map<String, String> contactNames { get; set; }


        public void createLists(){
            orderList = new List<Decimal>();
            for (String key : orders.keySet()) {
                orderList.add(orders.get(key));
            }
            quoteList = new List<Decimal>();
            for (String key : quotes.keySet()) {
                quoteList.add(quotes.get(key));
            }
            orderCountList = new List<Decimal>();
            for (String key : ordersCount.keySet()) {
                orderCountList.add(ordersCount.get(key));
            }

            quoteCountList = new List<Decimal>();
            for (String key : quotesCount.keySet()) {
                quoteCountList.add(quotesCount.get(key));
            }
        }
    }


}