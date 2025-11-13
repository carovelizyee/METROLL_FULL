/**
 * Created by cveli on 12/7/2023.
 */

public with sharing class MonthlySavingsEmailHelper{


    public static Boolean isTestingON {
        get {
            return (string)Label.Monthly_Savings_Test_ON == 'TRUE';
            }
    }
    private static Boolean addAccountName = isTestingON;
    private static Boolean emailCurrentUser = isTestingON;
    public static void MonthlyDiscountPerAccount(string oneAccountID){
        Date firstDayOfMonth = System.today().addMonths(-1).toStartOfMonth();
        Date lastDayOfMonth =  date.newInstance(firstDayOfMonth.year(),firstDayOfMonth.month(),date.daysInMonth(firstDayOfMonth.year(),firstDayOfMonth.month()));
        System.debug(firstDayOfMonth);
        System.debug(lastDayOfMonth);

        Map<string,AccountWrapper> contactsPerAccount = new Map<String, AccountWrapper>();

        List<AggregateResult> aggregateAccounts;
        if(string.isBlank(oneAccountID))
            aggregateAccounts = [SELECT AccountId, account.name accountName, Order_Contact__c contactID,  Order_Contact__r.name contactName, SUM(Total_Discount_Amount__c) totalDiscount
                                                        FROM Order
                                                        WHERE EffectiveDate >= :firstDayOfMonth AND EffectiveDate < :lastDayOfMonth
                                                        and Portal_Order__c = true
                                                        GROUP BY AccountId,account.name, Order_Contact__c, Order_Contact__r.Name
                                                        ORDER BY account.name, Order_Contact__r.Name];
        else
            aggregateAccounts = [SELECT AccountId, account.name accountName, Order_Contact__c contactID,  Order_Contact__r.name contactName, SUM(Total_Discount_Amount__c) totalDiscount
                                                    FROM Order
                                                    WHERE EffectiveDate >= :firstDayOfMonth AND EffectiveDate < :lastDayOfMonth
                                                    and Portal_Order__c = true
                                                    and AccountId = :oneAccountID
                                                    GROUP BY AccountId,account.name, Order_Contact__c, Order_Contact__r.Name
                                                    ORDER BY account.name, Order_Contact__r.Name];
        if(aggregateAccounts.size()>0) {
            for (AggregateResult aggregateAccount : aggregateAccounts) {
                string accountID = (String) aggregateAccount.get('AccountId');
                string accountName = (String) aggregateAccount.get('accountName');
                string contactID = (String) aggregateAccount.get('contactID');
                string contactName = (String) aggregateAccount.get('contactName');
                Decimal totalDiscount = (Decimal) aggregateAccount.get('totalDiscount');

                if (contactsPerAccount.containsKey(accountID) == false) {
                    AccountWrapper account = new AccountWrapper(accountID, accountName);
                    account.addContact(contactID, contactName, totalDiscount);
                    contactsPerAccount.put(accountID, account);
                } else {
                    AccountWrapper account = contactsPerAccount.get(accountID);
                    account.addContact(contactID, contactName, totalDiscount);
                }
            }

            system.debug(contactsPerAccount);
            //AccountWrapper acc = contactsPerAccount.get('001U700000104W9IAI');
            //System.debug(acc);


            if (contactsPerAccount.size() > 0) {
                List<Messaging.SingleEmailMessage> messages = new List<Messaging.SingleEmailMessage>();
                for (string accountID : contactsPerAccount.keySet()) {
                    AccountWrapper acc = contactsPerAccount.get(accountID);
                    if (acc != null)
                        messages.add(createEmail(acc.id, acc.name, lookupMonthName(firstDayOfMonth), BuildTable(acc.contacts), acc.contactIds));
                }

                if (messages.size() > 0) {
                    List<String> errors = new List<String>();
                    Messaging.SendEmailResult[] results = Messaging.sendEmail(messages);
                    if (results[0].success) {
                        System.debug('The email was sent successfully.');

                    } else {
                        errors.add(results[0].errors[0].message);
                    }

                    if (Test.isRunningTest()) {
                        errors.add('something');
                    }
                    if (errors.size() > 0) {
                        sendEmailToSysAdmin('Monthly Savings Process Errors', 'The Monthly Savings process failed, please review the following errors: \n' + errors.toString());
                    }
                }
            }
            else {
                sendEmailToSysAdmin('Monthly Savings Process - No Records', 'The Monthly Savings process for ' + lookupMonthName(firstDayOfMonth) + ' doesn\'t have any records');
            }
        }
        else {
            sendEmailToSysAdmin('Monthly Savings Process - No Records', 'The Monthly Savings process for ' + lookupMonthName(firstDayOfMonth) + ' doesn\'t have any records');
        }
    }

    private static void sendEmailToSysAdmin(string subject, string body){
        Messaging.SingleEmailMessage errorMessage = new Messaging.SingleEmailMessage();
        errorMessage.subject = subject;
        errorMessage.setUseSignature(false);
        errorMessage.setBccSender(false);
        errorMessage.setSaveAsActivity(true);
        errorMessage.setPlainTextBody(body);
        string toAdress = label.Monthly_Savings_Error_Email;

        List<string> toAdresses = toAdress.split(';');
        if (emailCurrentUser) {
            toAdresses.add(UserInfo.getUserId());
        }
        errorMessage.toAddresses = toAdresses;
        List<Messaging.SingleEmailMessage> messages = new List<Messaging.SingleEmailMessage>();
        messages.add(errorMessage);
        List<Messaging.SendEmailResult> results = Messaging.sendEmail(messages);
        if (results[0].success) {
            System.debug('The email was sent successfully.');

        } else {
            System.debug(results[0].errors[0].message);
        }
    }
    private static Messaging.SingleEmailMessage createEmail(string accountID,string accountName, string month, string contactsTable, list<string> contactlist) {

        EmailTemplate emailTemplate = [SELECT Id, Subject, Description, HtmlValue, DeveloperName, Body FROM EmailTemplate WHERE DeveloperName = 'Monthly_Savings'];

        if (emailTemplate != null) {
            string htmlBody = emailTemplate.HtmlValue.replace('[CONTACTTABLE]', contactsTable);

            Messaging.SingleEmailMessage message = new Messaging.SingleEmailMessage();
            if (string.isNotBlank(emailTemplate.subject)) {
                message.subject = emailTemplate.subject.replace('[MONTH]', month);
            }

            if (addAccountName)
                message.subject = '[' + accountName + ']' + message.subject;

            message.setUseSignature(false);
            message.setBccSender(false);
            message.setSaveAsActivity(true);
            message.setWhatId(accountID);
            message.setHtmlBody(htmlBody);
            if (emailCurrentUser) {
                contactlist.add(UserInfo.getUserId());
            }
            message.toAddresses = contactlist;

            return message;
        }
        return null;
    }
    private static string BuildTable(List<ContactWrapper> contacts){
        string header = '<table id="m_-3207972268902866864m_5684963172884528595x_x_tableSelected0" style="margin-left: auto; margin-right: auto;" border="1">' +
                '    <tbody>' +
                '    <tr>' +
                '        <td>' +
                '            <p align="center"><strong>Contact</strong></p>' +
                '        </td>' +
                '        <td>' +
                '            <p align="center"><strong>Amount ($)</strong></p>' +
                '        </td>' +
                '    </tr>';
        string footer='</tbody></table>' ;
        string onerow = '<tr>' +
                '        <td>' +
                '            <p>[Contact]</p>' +
                '        </td>' +
                '        <td style="text-align: right;">' +
                '            <p>[Amount]</p>' +
                '        </td>' +
                '    </tr>';
        string rows='';
        for(ContactWrapper contact: contacts){
            if(contact.discount != null && contact.discount != 0)
                rows = rows + onerow.replace('[Contact]',contact.Name).replace('[Amount]',string.valueOf(contact.discount));
        }
        System.debug(header + rows + footer);
        return header + rows + footer;

    }
    private static String lookupMonthName(Date d) {
        Map<Integer,String> monthNames = new Map<Integer,String>{
                1 => 'January',
                2 => 'February',
                3 => 'March',
                4 => 'April',
                5 => 'May',
                6 => 'June',
                7 => 'July',
                8 => 'August',
                9 => 'September',
                10 => 'October',
                11 => 'November',
                12 => 'December'
        };
        try {
            return monthNames.get(d.month());
        } catch(NullPointerException e) {
            return null;
        }
    }

    class AccountWrapper{
        AccountWrapper(string theID, string theName){
            id = theID;
            name = theName;

            contacts = new List<ContactWrapper>();
            contactIds = new List<String>();
        }
        public void addContact(string id, string name , Decimal discount){
            ContactWrapper contact = new ContactWrapper();
            contact.id = id;
            contact.Name = name;
            contact.discount = discount;

            contacts.add(contact);
            contactIds.add(id);
        }
        string id;
        string name;
        List<ContactWrapper> contacts;
        List<string> contactIds;

    }
    class ContactWrapper{
        string id;
        string Name;
        Decimal discount;
    }
}