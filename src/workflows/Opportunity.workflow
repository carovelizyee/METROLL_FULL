<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>Copy_standard_opportunity_name</fullName>
        <description>Copy concatenated value to opportunity name</description>
        <field>Name</field>
        <formula>valGeneratedOppName__c</formula>
        <name>Copy standard opportunity name</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <rules>
        <fullName>Opportunity - Populate Standard Opportunity Name</fullName>
        <actions>
            <name>Copy_standard_opportunity_name</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>Opportunity.Name</field>
            <operation>notEqual</operation>
            <value>NULL</value>
        </criteriaItems>
        <description>Set opportunity to name one time using standard naming convention</description>
        <triggerType>onCreateOnly</triggerType>
    </rules>
</Workflow>
