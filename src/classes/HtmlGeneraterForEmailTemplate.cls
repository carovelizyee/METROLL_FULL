public class HtmlGeneraterForEmailTemplate {

      
    public string gethtml(Account acc)    
    {
        String html= '<html> <body> <style type="text/css"> body {font-family: Courier; size: 12pt;} table { border-width: 5px; /*border-spacing: 5px; border-style: dashed; border-color: #FF0000;*/ background-color: #FFFFFF; } td { border-width: 1px; padding:4px; border-style: solid; border-color: #000000; background-color: #FFEECC; } th { color: #000000; padding:4px; border-width: 1px ; border-style: solid ; border-color: #000000; background-color: #FFFFF0; } </style> <font face="arial" size="2"> <p>Hello ,</p> <p>Below is the details of Sales Order related to the Account : ';
        html = html +  '<b>' + acc.name + '</b>';
        
        html = html + '.</p> <br/> <table border="1" style="border-collapse: collapse;text-align:centre; padding:4px;"> <tr> <th>Customer Name</th> <th>Credit Status</th> <th>Phone</th> <th>Email</th></tr> <tr>';	
        html = html + '<td>' + acc.name + '</td>';
        
        string Order_Release_Status_c = '';
        if(acc.Order_Release_Status__c != null)
        {
            Order_Release_Status_c = acc.Order_Release_Status__c;
        }
        string phone = '';
        if(acc.Phone != null)
        {
           phone =  acc.Phone;
        }
        
        string email = '';
        if(acc.Email__c != null)
        {
          email =  acc.Email__c;
         } 
        
        html = html + '<td>' + Order_Release_Status_c + '</td>';
        html = html + '<td>' + phone + '</td>';
        html = html + '<td>' + email + '</td> </tr> </table> <h5> Detail For WorkOrder are as follow : </h5> ';

        html = html + getTableBody(acc.WorkOrders__r);
        html = html + '<p>Thanks</p> </font> </body> </html>';
        system.debug(html);
        return html;
    }
    
    public static string getTableBody(List<WorkOrder__c> myList)
    {
    	String htmlBody = '';

    	//open table..
   		 htmlBody = '<table border="1" style="border-collapse:collapse; text-align:centre;padding:4px;"><tr><th>Quickbooks sales order</th><th>Delivery Area</th> <th>Item Produced</th> <th>Longest Length</th> <th>Scheduled Due Date</th> </tr>';

    	//iterate over list and output columns/data into table rows...
    	for(WorkOrder__c l : myList)
        {

            String Quickbooks_sales_order = l.Customer_Order_No__c; if(l.Customer_Order_No__c == null){Quickbooks_sales_order = '';} 
            String Delivery_Area =   l.Delivery_Area__c;if(l.Delivery_Area__c == null){Delivery_Area = '';}
            String Item_Produced = l.Product_to_Manufacture_Description__c; if(l.Product_to_Manufacture_Description__c == null){Item_Produced = '';}
            String Longest_Length = String.valueOf(l.Longest_Length__c); if(l.Longest_Length__c == null){Longest_Length = '';}
            String Scheduled_Due_Date = String.valueOf(l.Work_Order_Due_Date__c);if(l.Work_Order_Due_Date__c == null){Scheduled_Due_Date = '';}
    
            htmlBody += '<tr><td>' + Quickbooks_sales_order + '</td><td>' + Delivery_Area + '</td><td>' + Item_Produced + '</td><td>' + Longest_Length + '</td><td>' + Scheduled_Due_Date + '</td></tr>';
    	}
    	//close table...	
    	htmlBody += '</table>';
        
    	return htmlBody;
	}
    
    
}