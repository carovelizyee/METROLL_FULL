public class PDFGeneratorList{
    
    ApexPages.StandardSetController setCon;
    
    public PDFGeneratorList(ApexPages.StandardSetController controller)
    {
        setCon = controller;
        // doSomething();
    }

    public pageReference doSomething()
    {
        List<SObject> records = setCon.getSelected();
        List<Id> recordIds = new List<Id>();
        Id recordId;
        for(SObject record : records) {
            recordIds.add(record.Id);
            recordId = record.Id;
        }
        
        if(recordIds.size() > 0) {
            PageReference pr = new PageReference('/apex/PDFGeneratorPage');
            pr.getParameters().put('recordIds', JSON.serialize(recordIds));
            pr.getParameters().put('id', recordId);
            return pr;
        }
        return null;
    }
}