<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <alerts>
        <fullName>Account_Credit_exceeded_notification</fullName>
        <description>Account Credit exceeded notification</description>
        <protected>false</protected>
        <recipients>
            <recipient>ash@metroll.com</recipient>
            <type>user</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>unfiled$public/Account_Credit_Exceeded</template>
    </alerts>
    <rules>
        <fullName>Account Credit Exceeded</fullName>
        <active>true</active>
        <description>Time based to send email notification when credit line has been exceeded.</description>
        <formula>AND(
Max_Account_Limit__c &gt; 0,
 Total_Order_Balance_Due__c +  Total_Invoice_Balance_Due__c &gt;  Max_Account_Limit__c 
)</formula>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
        <workflowTimeTriggers>
            <actions>
                <name>Account_Credit_exceeded_notification</name>
                <type>Alert</type>
            </actions>
            <timeLength>1</timeLength>
            <workflowTimeTriggerUnit>Hours</workflowTimeTriggerUnit>
        </workflowTimeTriggers>
    </rules>
</Workflow>
