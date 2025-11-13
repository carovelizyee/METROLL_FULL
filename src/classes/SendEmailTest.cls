@isTest
private class SendEmailTest {

	private static testMethod void test() {
	    Account account = new Account();
        account.Name = 'test';
        account.Email__c = 'test873682@test.com';
        
        insert account;
        Order order = new Order();
        order.AccountId = account.Id;
        order.Payment_Terms__c = 'Prepay';
        order.Status = 'Created';
        order.EffectiveDate = Date.today();
        
        insert order;
        
        List<Id> recordIds = new List<Id>();
        recordIds.add(order.Id);
        
        Test.startTest();
        Test.setCurrentPage(Page.PDFGeneratorPage);
        
        apexpages.currentpage().getparameters().put('id', order.Id);
        apexpages.currentpage().getparameters().put('recordIds', JSON.serialize(recordIds));
        
        PDFGeneratorPageController controller = new PDFGeneratorPageController();
        
        controller.generate();
        controller.save();
        controller.cancel();
        controller.getItems();
        PageReference sendPage = controller.send();
        
        Test.setCurrentPage(sendPage);
        sendPage.getParameters().put('toMail', 'testToEmail@solutionhuddle.com');
        sendPage.getParameters().put('ccMail', 'testCCEmail@solutionhuddle.com');
        sendPage.getParameters().put('repMail', 'testToEmail@solutionhuddle.com');
        
        SendEmail sendEmailController = new SendEmail();
        sendEmailController.body = 'test';
        sendEmailController.getItems();
        sendEmailController.sendMail();
        sendEmailController.cancel();
        sendEmailController.onTemplateChange();
        sendEmailController.Attach();
        
        if(sendEmailController.emailTemplates.size() > 1) {
	        sendEmailController.selectedEmailTemplateOption = sendEmailController.emailTemplates.get(1).Id;
            sendEmailController.onTemplateChange();
        }
        
        Test.stopTest();
	}

}