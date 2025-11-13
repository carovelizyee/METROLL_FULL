<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>Set_Tax_Percentage_to_0</fullName>
        <description>Set sales tax percentage to 0</description>
        <field>Sales_Tax_Percentage__c</field>
        <name>Set Tax Percentage to 0</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Null</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Set_calculated_tax_amount_in_Quote_Tax</fullName>
        <field>Tax</field>
        <formula>Sales_Tax_Percentage__c  *  valTaxableTotalPrice_QLE__c</formula>
        <name>Set calculated tax amount in Quote Tax</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>true</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Update_Quote_Name_Field</fullName>
        <description>Copy value to Quote Name</description>
        <field>Name</field>
        <formula>QuoteNumber  &amp; &quot;-&quot; &amp;  Opportunity.Account.Name</formula>
        <name>Update Quote Name Field</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <rules>
        <fullName>Copy calculated tax amount if values do not match</fullName>
        <actions>
            <name>Set_calculated_tax_amount_in_Quote_Tax</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Copies calculated tax amount and inserts into standard Quote Tax Field</description>
        <formula>valCalculatedTaxAmount_QLE__c  &lt;&gt;   Tax</formula>
        <triggerType>onAllChanges</triggerType>
    </rules>
    <rules>
        <fullName>Copy calculated tax amount to Quote tax field</fullName>
        <actions>
            <name>Set_calculated_tax_amount_in_Quote_Tax</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <description>Copies calculated tax amount and inserts into standard Quote Tax Field</description>
        <formula>Sales_Tax_Percentage__c  &gt; 0</formula>
        <triggerType>onAllChanges</triggerType>
    </rules>
    <rules>
        <fullName>Quote - When created only</fullName>
        <actions>
            <name>Update_Quote_Name_Field</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>Quote.QuoteNumber</field>
            <operation>notEqual</operation>
            <value>NULL</value>
        </criteriaItems>
        <description>Used right now to set Quote Name to Quote Number initially</description>
        <triggerType>onCreateOnly</triggerType>
    </rules>
</Workflow>
