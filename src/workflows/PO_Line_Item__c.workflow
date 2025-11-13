<?xml version="1.0" encoding="UTF-8"?>
<Workflow xmlns="http://soap.sforce.com/2006/04/metadata">
    <fieldUpdates>
        <fullName>Copy_Coil_Description_to_PO_Line</fullName>
        <description>Copies Material description to coil po line description</description>
        <field>Line_Item_Description__c</field>
        <formula>Material_Name__r.Material_Description__c</formula>
        <name>Copy Coil Description to PO Line</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>false</reevaluateOnChange>
    </fieldUpdates>
    <fieldUpdates>
        <fullName>Copy_coil_width_picklist_value</fullName>
        <description>Copies coil width picklist value from material and stores in text format in po line</description>
        <field>valuetxtCoilWidth__c</field>
        <formula>TEXT(Material_Name__r.Coil_Width__c)</formula>
        <name>Copy coil width picklist value</name>
        <notifyAssignee>false</notifyAssignee>
        <operation>Formula</operation>
        <protected>false</protected>
        <reevaluateOnChange>true</reevaluateOnChange>
    </fieldUpdates>
    <rules>
        <fullName>Coil PO Line Created</fullName>
        <actions>
            <name>Copy_Coil_Description_to_PO_Line</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>PO_Line_Item__c.RecordTypeId</field>
            <operation>equals</operation>
            <value>Coil</value>
        </criteriaItems>
        <description>Set fields when created</description>
        <triggerType>onCreateOnly</triggerType>
    </rules>
    <rules>
        <fullName>Copy coil width if po line record type is coil</fullName>
        <actions>
            <name>Copy_coil_width_picklist_value</name>
            <type>FieldUpdate</type>
        </actions>
        <active>true</active>
        <criteriaItems>
            <field>PO_Line_Item__c.RecordTypeId</field>
            <operation>equals</operation>
            <value>Coil</value>
        </criteriaItems>
        <criteriaItems>
            <field>Material__c.Name</field>
            <operation>notEqual</operation>
            <value>Secondary Coils</value>
        </criteriaItems>
        <criteriaItems>
            <field>PO_Line_Item__c.Line_Item_Description__c</field>
            <operation>notContain</operation>
            <value>Utility</value>
        </criteriaItems>
        <description>If po line created with record type coil, perform field update to copy coil width from picklist</description>
        <triggerType>onAllChanges</triggerType>
    </rules>
</Workflow>
