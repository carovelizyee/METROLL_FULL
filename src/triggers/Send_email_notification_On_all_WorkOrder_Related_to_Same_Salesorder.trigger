trigger Send_email_notification_On_all_WorkOrder_Related_to_Same_Salesorder on WorkOrder__c (after update) 
{
    
     for (WorkOrder__c Wo : Trigger.new) 
     {
         
         if(Trigger.oldMap.get( Wo.Id ).Status__c != Trigger.newMap.get( Wo.Id ).Status__c && Trigger.oldMap.get( Wo.Id ).Date_Completed__c == Trigger.newMap.get( Wo.Id ).Date_Completed__c && Trigger.oldMap.get(Wo.Id).RecordTypeId == '01246000000hrha' )
         {
              if(Wo.Status__c == 'Completed')
             {
                 string QB_sales_order_no =   Wo.Customer_Order_No__c;
                 List<WorkOrder__c> Wolst = [Select Id ,Status__c from WorkOrder__c where Customer_Order_No__c =:QB_sales_order_no];
                  
                 boolean is_all_completed = true;
                 for(WorkOrder__c sin_wo :Wolst)
                 {
                     if(sin_wo.Status__c != 'Completed')
                     {
                         is_all_completed = false;
                         break;
                     }
                 }
                 if(is_all_completed)
                 {
                     List<Messaging.SingleEmailMessage> Final_emails = new  List<Messaging.SingleEmailMessage>();
                     Messaging.SingleEmailMessage final_mail =  new Messaging.SingleEmailMessage();
                     Account acc =[Select ID ,Name , Email__c, Order_Release_Status__c ,Phone ,(select id ,Customer_Order_No__c , Product_to_Manufacture_Description__c , Work_Order_Total_Linear_Ft__c,Work_Order_Due_Date__c ,Delivery_Area__c ,Longest_Length__c from WorkOrders__r where  Customer_Order_No__c =: QB_sales_order_no) From Account Where ID =:Wo.Customer_Account__c];
                     HtmlGeneraterForEmailTemplate HtGen = new HtmlGeneraterForEmailTemplate();
                     string htmlstr = HtGen.gethtml(acc);
                     final_mail.setToAddresses(new List<String>{'mvalles@fontana.metroll.com','ash@fontana.metroll.com','yetli@fontana.metroll.com','anand@metroll.com','anil.savani33@gmail.com'});
//final_mail.setToAddresses(new List<String>{'anil.savani13@gmail.com'});                     
                     final_mail.setHTMLBody(htmlstr);
                     final_mail.setSubject('Sales Order ' + QB_sales_order_no + ' is completed');
                     Final_emails.add(final_mail);
                     Messaging.sendEmail(Final_emails);               
                    
                 }
             }
             
         }
     }

}