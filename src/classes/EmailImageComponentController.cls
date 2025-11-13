public class EmailImageComponentController {
    public String imageName { get; set; }
    public String imageWidth { get; set; }
    public String imageHeight { get; set; }
    
 // Getting the Document Id and creating a Document Url.
    public String getStrLogoUrl(){
        List<Document> lstDocument = [SELECT Id FROM Document WHERE DeveloperName =:imageName];
		String strOrgId = UserInfo.getOrganizationId();
		String strLogoUrl = System.URL.getSalesforceBaseUrl().toExternalForm() + 
            				'/servlet/servlet.ImageServer?id='+lstDocument[0].Id +
            				'&oid=' + strOrgId;
        return strLogoUrl;
    }
}