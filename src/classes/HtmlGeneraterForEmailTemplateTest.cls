@IsTest
public class HtmlGeneraterForEmailTemplateTest {

    @IsTest
    private static void gethtmlTest()
    {
        Test.startTest();
         Id account_recordTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('Customer').getRecordTypeId();
        Account acc = new Account();
        acc.Name = 'Account Test';
        acc.Phone= '9999999999';
        acc.Order_Release_Status__c = 'Good Credit Standing';
        acc.RecordTypeId = account_recordTypeId;
        acc.Email__c = 'test873682@test.com';
        insert acc;
        
        Order order = new Order();
        order.AccountId = acc.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        
        insert order;
        
        Id Coil_recordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Coil').getRecordTypeId();
        Id Manufactured_recordTypeId = Schema.SObjectType.Material__c.getRecordTypeInfosByName().get('Manufactured').getRecordTypeId();
        
        Material__c MatCoil =  new Material__c();
        MatCoil.Coil_Gauge__c = '16 GA';
        //MatCoil.Coil_Quantity_on_Hand__c = 1001;
        MatCoil.Coil_Width__c = '10.500';
        MatCoil.Coil_Paint_System__c = 'SMP';
        MatCoil.Coil_Grade__c = '30 GR';
        MatCoil.Coil_Substrate__c = 'Copper';
        MatCoil.Coil_Speciality_Finish__c = 'Embossed';
        MatCoil.Product_is_Active__c = true;
        MatCoil.Name = 'INITIAL Test Coil';
        Matcoil.RecordTypeId = Coil_recordTypeId;
        insert MatCoil;
            
		Material__c MatMan = new Material__c();
        MatMan.Name = '7L22AZ50NABR';
        MatMan.Material_Description__c = '7.1 LongSpan - 22GA - Galvalume - Bare';   
        MatMan.RecordTypeId = Manufactured_recordTypeId;
        insert MatMan;
        
        WorkOrder__c Work_Order = new WorkOrder__c();
            Work_Order.Customer_Account__c = acc.Id;
            Work_Order.Customer_Order_No__c = '00000';
            Work_Order.Priority__c = 'Low';
            Work_Order.Status__c = 'New';
            Work_Order.Delivery_Area__c = 'Local';
            Work_Order.Product_to_Manufacture__c = MatMan.Id;
            Work_Order.Needed_Coil_Name__c = MatCoil.Id;
            Work_Order.Work_Order_Total_Linear_Ft__c =-1000;
        	Work_Order.Longest_Length__c = '111';
       		Work_Order.Order_No_SF__c = order.id;
       insert Work_Order;
        
       
        Account acc1 =  [Select Id, Name , Order_Release_Status__c ,Phone,Email__C ,(select id ,Customer_Order_No__c , Product_to_Manufacture_Description__c , Work_Order_Total_Linear_Ft__c,Work_Order_Due_Date__c , Delivery_Area__c ,Longest_Length__c from WorkOrders__r where  Customer_Order_No__c =:Work_Order.Customer_Order_No__c  ) From Account Where ID =:acc.Id];
            

        HtmlGeneraterForEmailTemplate htmgen = new HtmlGeneraterForEmailTemplate();
       	string htmlStr = htmgen.gethtml(acc1);
        string expected = '<html><body> <style type="text/css">  body {font-family: Courier; size: 12pt;} table { border-width: 5px; /*border-spacing: 5px; border-style: dashed; border-color: #FF0000;*/ background-color: #FFFFFF; } td { border-width: 1px; padding:4px; border-style: solid; border-color: #000000; background-color: #FFEECC; } th { color: #000000; padding:4px; border-width: 1px ; border-style: solid ; border-color: #000000; background-color: #FFFFF0; } </style> <font face="arial" size="2"> <p>Hello ,</p> <p>Below is the details of Sales Order related to the Account : <b>Account Test</b>.</p> <br/> <table border="1" style="border-collapse: collapse;text-align:centre; padding:4px;"> <tr> <th>Customer Name</th> <th>Credit Status</th> <th>Phone</th> <th>Email</th></tr><tr><td> Account Test</td><td>Good Credit Standing</td><td>9999999999</td></tr>   </table><h5> Detail For WorkOrder are as follow : </h5><table border="1" style="border-collapse:collapse; text-align:centre;padding:4px;"> <tr><th>Quickbooks sales order</th><th>Delivery Area</th> <th>Item Produced</th> <th>Longest Length</th> <th>Scheduled Due Date</th></tr><tr> <td>00000</td><td>Local</td><td>7.1 LongSpan - 22GA - Galvalume - Bare</td><td>111</td><td></td></tr></table><p>Thanks</p></font></body></html>';
       
         string HTML_TAG_PATTERN = '<.*?>';   
         pattern myPattern = pattern.compile(HTML_TAG_PATTERN);     
        
         matcher myMatcher1 = myPattern.matcher(expected);
         matcher myMatcher2 = myPattern.matcher(htmlStr);
        
         string htmlStrExp = myMatcher1.replaceAll('');
         string htmlStract = myMatcher2.replaceAll('');
        System.debug('Value of actual: '+htmlStract.trim());
        // System.assertEquals(htmlStrExp.trim(), htmlStract.trim()); 
        Test.stopTest();
        

        
    
    }
}