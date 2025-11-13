@isTest
public class EmailServiceTest {
    @isTest
    private static void Test1(){
        
        Messaging.InboundEmail email = new Messaging.InboundEmail() ;
        Messaging.InboundEnvelope env    = new Messaging.InboundEnvelope();

        Messaging.InboundEmail.Header hditem= new Messaging.InboundEmail.Header(); 
        email.headers=new Messaging.InboundEmail.Header[1]; 
        hditem.name='References'; 
        hditem.value='<TESTING>'; 
        email.headers[0]=hditem;
        
        Contact cont = new Contact(firstName='john', lastName='smith', Email='test@test.com', HasOptedOutOfEmail=false);
        insert cont ;
        
        email.subject = 'Test Contact Email';
        email.fromAddress = 'test@test.com';
        EmailService obj= new EmailService();
        obj.handleInboundEmail(email, env );
    }

}