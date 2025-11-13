public class OperatorsPrintAvailCoilsController {

    public Id recordId {get;set;}
    public String objLabel {get;set;}
    public String objName {get;set;}
    public Id recordTypeId {get;set;}
    public boolean isGenerated {get;set;}
    public string recordIds {get;set;}
    public string fileName {get;set;}

	public OperatorsPrintAvailCoilsController() {
	    isGenerated = true;
	    recordId = apexpages.currentpage().getparameters().get('id');
	    recordTypeId = apexpages.currentpage().getparameters().get('recordTypeId');
	    recordIds = apexpages.currentpage().getparameters().get('recordIds');
        fileName = apexpages.currentpage().getparameters().get('fileName');
	    
	    SObjectType objType = recordId.getsobjecttype();
	    Schema.DescribeSObjectResult describe = objType.getDescribe();
        this.objLabel = describe.getLabel();
        this.objName = describe.getName();
    
        if(recordIds == null) {
            recordIds = JSON.serialize(new List<Id> {recordId} );
        }
        
        if(fileName != null) {
        	fileName = fileName + '.pdf';
        }
        else {
            fileName= objLabel + ' from ' + Datetime.now().format('MM/dd/yyyy h:mm a') + '.pdf';
        }
	}
  
    public PageReference done() {
        return new PageReference('/apex/OperatorsWorkOrderDetails?id='+ recordId);
    }


}