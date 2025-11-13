<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <alerts>
        <fullName>Automatic_Receipts_Emailed_When_Customers_Make_Credit_Card_Cash_Payments</fullName>
        <description>Automatic Receipts Emailed When Customers Make Credit Card &amp; Cash Payments</description>
        <protected>false</protected>
        <recipients>
            <field>pymt__Contact__c</field>
            <type>contactLookup</type>
        </recipients>
        <senderAddress>accounting@fontana.metroll.com</senderAddress>
        <senderType>OrgWideEmailAddress</senderType>
        <template>pymt__PaymentConnect/Credit_Card_or_Cash_Payment_Receipt</template>
    </alerts>
    <alerts>
        <fullName>pymt__Send_Payment_Request_Email</fullName>
        <description>Send Payment Request Email</description>
        <protected>false</protected>
        <recipients>
            <field>pymt__Contact__c</field>
            <type>contactLookup</type>
        </recipients>
        <senderType>CurrentUser</senderType>
        <template>pymt__PaymentConnect/pymt__PaymentConnect_Payment_Request</template>
    </alerts>
    <fieldUpdates>
        <fullName>pymt__Uncheck_Trigger_Payment_Request</fullName>
        <description>Unchecks the Trigger Payment Request checkbox.</description>
        <field>pymt__Trigger_Payment_Request__c</field>
        <literalValue>0</literalValue>
        <name>Uncheck Trigger Payment Request</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Literal</operation>
        <protected>true</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <rules>
        <fullName>Payment Auto Receipt</fullName>
        <actions>
            <name>Automatic_Receipts_Emailed_When_Customers_Make_Credit_Card_Cash_Payments</name>
            <type>Alert</type>
        </actions>
        <active>true</active>
        <booleanFilter>1 AND 2 AND (3 OR 4)</booleanFilter>
        <criteriaItems>
            <field>pymt__PaymentX__c.pymt__Status__c</field>
            <operation>equals</operation>
            <value>Completed</value>
        </criteriaItems>
        <criteriaItems>
            <field>pymt__PaymentX__c.pymt__Amount__c</field>
            <operation>greaterThan</operation>
            <value>0</value>
        </criteriaItems>
        <criteriaItems>
            <field>pymt__PaymentX__c.pymt__Payment_Type__c</field>
            <operation>equals</operation>
            <value>Cash</value>
        </criteriaItems>
        <criteriaItems>
            <field>pymt__PaymentX__c.pymt__Payment_Type__c</field>
            <operation>equals</operation>
            <value>Credit Card</value>
        </criteriaItems>
        <description>This will send a credit card payment receipt anytime a customer makes a credit card payment</description>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
    <rules>
        <fullName>pymt__Sample Send Payment Request on Trigger</fullName>
        <actions>
            <name>pymt__Send_Payment_Request_Email</name>
            <type>Alert</type>
        </actions>
        <actions>
            <name>pymt__Uncheck_Trigger_Payment_Request</name>
            <type>FieldUpdate</type>
        </actions>
        <active>false</active>
        <criteriaItems>
            <field>pymt__PaymentX__c.pymt__Amount__c</field>
            <operation>greaterThan</operation>
            <value>0</value>
        </criteriaItems>
        <criteriaItems>
            <field>pymt__PaymentX__c.pymt__Status__c</field>
            <operation>notEqual</operation>
            <value>Completed</value>
        </criteriaItems>
        <criteriaItems>
            <field>pymt__PaymentX__c.pymt__Trigger_Payment_Request__c</field>
            <operation>equals</operation>
            <value>True</value>
        </criteriaItems>
        <description>Sends a payment request email when the Trigger Payment Request checkbox is ticked (e.g. by batch payment processing scripts).</description>
        <triggerType>onCreateOrTriggeringUpdate</triggerType>
    </rules>
</Workflow>
