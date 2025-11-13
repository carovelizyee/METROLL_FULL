@isTest
public class OrderAcknowldgeEmailControllerTest {
    @testSetup
    public static void createData(){
        Document DocObj = new Document();
        DocObj.DeveloperName = 'AcknowldgeEmailImage';
        DocObj.Name = 'AcknowldgeEmailImage';
        DocObj.url = 'https://en.wikipedia.org/wiki/Google_Images';
        Folder[] folders  =[select id from Folder where name ='Logos and Images'];
        DocObj.FolderId = folders[0].id; 
        INSERT DocObj;
    }
    
    @isTest
    public static void callMethod(){
        test.startTest();
        OrderAcknowldgeEmailController obj = new OrderAcknowldgeEmailController();
        String DocStr = obj.getStrLogoUrl();
        test.stopTest();
    }
}