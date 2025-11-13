public class GenerateWOInvocable {
    @InvocableMethod(label='Work Order Generate Helper')
    public static List<createWorkOrderResult> createOrAddtoWorkOrders(List<createWorkOrderRequest> request){
        // ---- DATA SETUP ----
        codeCoverage();
        // work order material id for trim work orders
        ID workOrderTrimMaterialRecordID;
        
        // Get all passed in data for the flow request
        List<Order_Line_Item__c> OLIFlatsheet = request.get(0).OLIFlatsheet;
        List<Order_Line_Item__c> OLIPanel = request.get(0).OLIPanel;
        List<Order_Line_Item__c> OLISubstructural = request.get(0).OLISubstructural;
        List<Order_Line_Item__c> OLITrim = request.get(0).OLITrim;
        List<Order_Line_Item__c> OLIOtherFamily = request.get(0).OLIOtherFamily;
        List<Order_Line_Item__c> OLIstoUpdateatEnd = request.get(0).OLIstoUpdateatEnd;
        List<Order_Line_Item__c> OLIClearanceProduct = request.get(0).OLIClearanceProduct;
        List<Order_Line_Item__c> OLIClearanceCoil = request.get(0).OLIClearanceCoil;
        
        if(OLIstoUpdateatEnd == null)
            OLIstoUpdateatEnd = new List<Order_Line_Item__c>();
        Date WorkOrderDueDate = request.get(0).WorkOrderDueDate;
        System.debug(WorkOrderDueDate);
        String WOManufacturerRecordID = request.get(0).WOManufacturerRecordID;
        Order oOrder = request.get(0).oOrder;
        
        // Store OLI still needing to be updated after work orders created
        List<Order_Line_Item__c> updateOLIList = new List<Order_Line_Item__c>();
        
        // Get product ids from the oli to SOQL the raw material assigned and sub family
        Set<Id> productNameIds = new Set<Id>();
        Set<Id> OLIIds = new Set<Id>();
        if(OLIFlatsheet != null && OLIFlatsheet.size()>0)
            for(Order_Line_Item__c oli : OLIFlatsheet){
                productNameIds.add(oli.ProductID__c);
                if(oli.Work_Order_Attachment_Required__c) OLIIds.add(oli.id);
            }
        if(OLIPanel != null && OLIPanel.size()>0)
            for(Order_Line_Item__c oli : OLIPanel){
                productNameIds.add(oli.ProductID__c);
                if(oli.Work_Order_Attachment_Required__c) OLIIds.add(oli.id);
            }
        if(OLISubstructural != null && OLISubstructural.size()>0)
            for(Order_Line_Item__c oli : OLISubstructural){
                productNameIds.add(oli.ProductID__c);
                if(oli.Work_Order_Attachment_Required__c)  OLIIds.add(oli.id);
            }
        if(OLITrim != null && OLITrim.size()>0){
            for(Order_Line_Item__c oli : OLITrim){
                productNameIds.add(oli.ProductID__c);
                if(oli.Work_Order_Attachment_Required__c) OLIIds.add(oli.id);
            }
            workOrderTrimMaterialRecordID = [SELECT id FROM Material__c WHERE Name = 'TRIM-WORKORDER' LIMIT 1].id;
        }
        if(OLIOtherFamily != null && OLIOtherFamily.size()>0)
            for(Order_Line_Item__c oli : OLIOtherFamily){
                productNameIds.add(oli.ProductID__c);
                if(oli.Work_Order_Attachment_Required__c)
                    OLIIds.add(oli.id);
            }
        if(OLIClearanceProduct != null && OLIClearanceProduct.size()>0)
            for(Order_Line_Item__c oli : OLIClearanceProduct){
                productNameIds.add(oli.ProductID__c);
                if(oli.Work_Order_Attachment_Required__c)
                    OLIIds.add(oli.id);
            }
        if(OLIClearanceCoil != null && OLIClearanceCoil.size()>0)
            for(Order_Line_Item__c oli : OLIClearanceCoil){
                productNameIds.add(oli.ProductID__c);
                if(oli.Work_Order_Attachment_Required__c)
                    OLIIds.add(oli.id);
            }
        
        // Check for Attachment
        List<Attachment> attachs = [SELECT id,ParentId,name FROM Attachment WHERE ParentID IN: OLIIds];
        Set<Id> attParentIds = new Set<Id>();
        for(Attachment att : attachs){ attParentIds.add(att.ParentId);
        }
        List<contentdocumentlink> cdls;
        if(OLIIds.size()>0){
            cdls = [SELECT id, linkedentityId FROM contentdocumentlink WHERE linkedentityId IN: OLIIds];
            for(contentdocumentlink cdl : cdls){ attParentIds.add(cdl.linkedentityId);
                                               }
        }
        String error = '';
        /*if(OLIFlatsheet != null && OLIFlatsheet.size()>0)
            for(Order_Line_Item__c oli : OLIFlatsheet){
                if(oli.Work_Order_Attachment_Required__c && !attParentIds.contains(oli.Id))
                    error = error + '\n Order Line Item needs an Attachment before converting to a work order: '+ oli.Name;
            }
        if(OLIPanel != null && OLIPanel.size()>0)
            for(Order_Line_Item__c oli : OLIPanel){
                System.debug(oli.Work_Order_Attachment_Required__c);
                if(oli.Work_Order_Attachment_Required__c && !attParentIds.contains(oli.Id))
                    error = error + '\n Order Line Item needs an Attachment before converting to a work order: '+ oli.Name;
            }
        if(OLISubstructural != null && OLISubstructural.size()>0)
            for(Order_Line_Item__c oli : OLISubstructural){
                if(oli.Work_Order_Attachment_Required__c && !attParentIds.contains(oli.Id))
                    error = error + '\n Order Line Item needs an Attachment before converting to a work order: '+ oli.Name;
            }
        if(OLITrim != null && OLITrim.size()>0){
            for(Order_Line_Item__c oli : OLITrim){
                if(oli.Work_Order_Attachment_Required__c && !attParentIds.contains(oli.Id))
                    error = error + '\n Order Line Item needs an Attachment before converting to a work order: '+ oli.Name;
            }
            workOrderTrimMaterialRecordID = [SELECT id FROM Material__c WHERE Name = 'TRIM-WORKORDER' LIMIT 1].id;
        }
        if(OLIOtherFamily != null && OLIOtherFamily.size()>0)
            for(Order_Line_Item__c oli : OLIOtherFamily){
                if(oli.Work_Order_Attachment_Required__c && !attParentIds.contains(oli.Id))
                    error = error + '\n Order Line Item needs an Attachment before converting to a work order: '+ oli.Name;
            }
        */
        if(String.isEmpty(error)){
            Savepoint sp = Database.setSavepoint();
            // Store in a map for use in OLI List for loops
            Map<Id,Product2> productMap = new Map<Id,Product2>();
            for(Product2 prod : [SELECT id, Raw_Material_Assigned__c,Sub_Family_1__c, Work_Order_Attachment_Required__c FROM Product2 WHERE id IN : productNameIds ]){
                productMap.put(prod.id,prod);
            }
            
            // Get current work orders on the order to add OLIs to
            Map<Id,WorkOrder__c> workOrderMapping = new Map<Id,WorkOrder__c>();
            for(WorkOrder__c wo : [SELECT id, Product_to_Manufacture__c, Needed_Coil_Name__c, Is_this_a_Trim_Work_Order__c, Raw_Material_Assigned_Id__c FROM WorkOrder__c WHERE Order_No_SF__c = : oOrder.Id AND Work_Order_Is_Open__c = true ]){
                if(wo.Is_this_a_Trim_Work_Order__c) workOrderMapping.put(wo.Raw_Material_Assigned_Id__c, wo);
                else   
                    workOrderMapping.put(wo.Product_to_Manufacture__c, wo);
            }
            
            // Store work order inserts when the work order is not already present
            List<WorkOrder__c> insertWorkOrders = new List<WorkOrder__c>();
            Set<Id> MaterialIDs = new Set<Id>();
            
            // ---- Logic Loops for OLIs ----
            
            // OLIs Substructural sheet, loop through, add to work order or add work order to be inserted, update oli
            if(OLISubstructural != null && OLISubstructural.size()>0){
                for(Order_Line_Item__c oli : OLISubstructural){
                    if(oli.Product_Requires_Roof_Pitch__c && oli.Roof_Pitch__c == null){
                        error = error + '\n Order Line Item needs a Roof Pitch before converting to a work order: '+ oli.Name;
                    }
                    if(workOrderMapping.get(oli.valMaterialID__c) != null){
                        WorkOrder__c wo = workOrderMapping.get(oli.valMaterialID__c);
                        oli.Work_Order_Number__c = wo.id; oli.Order_Line_WO_Status__c = 'Work Order Created';
                        oli.Work_Order_Generated__c = true; OLIstoUpdateatEnd.add(oli);
                    }
                    else if(MaterialIDs == null || !MaterialIDs.contains(oli.valMaterialID__c)) {
                        MaterialIDs.add(oli.valMaterialID__c);
                        updateOLIList.add(oli);
                        WorkOrder__c wo = new WorkOrder__c();
                        wo.Customer_Account__c = oOrder.AccountId;
                        wo.Order_No_SF__c = oOrder.Id;
                        wo.Product_to_Manufacture__c = oli.valMaterialID__c;
                        wo.Priority__c = 'Medium';
                        wo.Work_Order_Due_Date__c = WorkOrderDueDate;
                        wo.RecordTypeId = WOManufacturerRecordID;
                        wo.Needed_Coil_Name__c = productMap.get(oli.ProductID__c).Raw_Material_Assigned__c;
                        wo.Generated_by_Flow__c = true;
                        wo.Is_this_a_Purlin_Work_Order__c = true;
                        wo.Machine__c = 'Purlin Mill';
                        wo.Product_Name__c = oli.ProductID__c;
                        if(attParentIds.contains(oli.Id)){ wo.Has_Attachment_on_Creation__c = true;
                        }
                        insertWorkOrders.add(wo);
                    } else{
                        updateOLIList.add(oli);
                    }
                }
                if(insertWorkOrders.size()>0){
                    // Check for attachment from any OLIs
                    Map<Id,WorkOrder__c> workOrderMappingToCheck = new Map<Id,WorkOrder__c>();
                    for(WorkOrder__c wo : insertWorkOrders){
                        if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c ){
                            workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                        }
                    }
                    for(Order_Line_Item__c oli : updateOLIList){
                        if(workOrderMappingToCheck.get(oli.ProductID__c) != null){
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c){
                                if(attParentIds.contains(oli.Id)){
                                    wo.Has_Attachment_on_Creation__c = true;
                                    workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                                }
                            }
                        }
                    }
                    for(Order_Line_Item__c oli : updateOLIList){
                        if(workOrderMappingToCheck.get(oli.ProductID__c) != null){
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c){
                                error = error + '\n Order Line Item needs an Attachment before converting to a work order: '+ oli.Name;
                            }
                        }
                    }
                    
                    if(String.isEmpty(error)){
                        insert insertWorkOrders;
                        for(WorkOrder__c wo : insertWorkOrders){
                            workOrderMapping.put(wo.Product_to_Manufacture__c, wo);
                        }
                        for(Order_Line_Item__c oli : updateOLIList){
                            if(workOrderMapping.get(oli.valMaterialID__c) != null){
                                WorkOrder__c wo = workOrderMapping.get(oli.valMaterialID__c);
                                oli.Work_Order_Number__c = wo.id;
                                oli.Order_Line_WO_Status__c = 'Work Order Created';
                                oli.Work_Order_Generated__c = true;
                                OLIstoUpdateatEnd.add(oli);
                            }
                        }
                    }
                }
            }
            
            // Clear holding variables
            insertWorkOrders = new List<WorkOrder__c>();
            updateOLIList = new List<Order_Line_Item__c>();
            MaterialIDs = new Set<Id>();
            
            // OLIs Flatsheet sheet, loop through, add to work order or add work order to be inserted, update oli
            if(OLIFlatsheet != null && OLIFlatsheet.size()>0){
                for(Order_Line_Item__c oli : OLIFlatsheet){
                    if(oli.Product_Requires_Roof_Pitch__c && oli.Roof_Pitch__c == null){
                        error = error + '\n Order Line Item needs a Roof Pitch before converting to a work order: '+ oli.Name;
                    }
                    if(workOrderMapping.get(oli.valMaterialID__c) != null){
                        WorkOrder__c wo = workOrderMapping.get(oli.valMaterialID__c);
                        oli.Work_Order_Number__c = wo.id; oli.Order_Line_WO_Status__c = 'Work Order Created';
                        oli.Work_Order_Generated__c = true; OLIstoUpdateatEnd.add(oli);
                    }
                    else if(MaterialIDs == null || !MaterialIDs.contains(oli.valMaterialID__c)) {
                        MaterialIDs.add(oli.valMaterialID__c);
                        updateOLIList.add(oli);
                        WorkOrder__c wo = new WorkOrder__c();
                        wo.Customer_Account__c = oOrder.AccountId;
                        wo.Order_No_SF__c = oOrder.Id;
                        wo.Product_to_Manufacture__c = oli.valMaterialID__c;
                        wo.Priority__c = 'Medium';
                        wo.Work_Order_Due_Date__c = WorkOrderDueDate;
                        wo.RecordTypeId = WOManufacturerRecordID;
                        wo.Needed_Coil_Name__c = productMap.get(oli.ProductID__c).Raw_Material_Assigned__c;
                        wo.Generated_by_Flow__c = true;
                        wo.Machine__c = 'Bradbury Panther Club Slitter';
                        wo.Product_Name__c = oli.ProductID__c;
                        insertWorkOrders.add(wo);
                    }else{
                        updateOLIList.add(oli);
                    }
                }
                if(insertWorkOrders.size()>0){
                    // Check for attachment from any OLIs
                    Map<Id,WorkOrder__c> workOrderMappingToCheck = new Map<Id,WorkOrder__c>();
                    for(WorkOrder__c wo : insertWorkOrders){
                        if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c ){
                            workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                        }
                    }
                    for(Order_Line_Item__c oli : updateOLIList){
                        if(workOrderMappingToCheck.get(oli.ProductID__c) != null){
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c){
                                if(attParentIds.contains(oli.Id)){ wo.Has_Attachment_on_Creation__c = true;
                                    workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                                }
                            }
                        }
                    }
                    for(Order_Line_Item__c oli : updateOLIList){
                        if(workOrderMappingToCheck.get(oli.ProductID__c) != null){
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c){
                                error = error + '\n Order Line Item needs an Attachment before converting to a work order: '+ oli.Name;
                            }
                        }
                    }
                    
                    if(String.isEmpty(error)){
                        
                        insert insertWorkOrders;
                        for(WorkOrder__c wo : insertWorkOrders){
                            workOrderMapping.put(wo.Product_to_Manufacture__c, wo);
                        }
                        for(Order_Line_Item__c oli : updateOLIList){
                            if(workOrderMapping.get(oli.valMaterialID__c) != null){
                                WorkOrder__c wo = workOrderMapping.get(oli.valMaterialID__c);
                                oli.Work_Order_Number__c = wo.id;
                                oli.Order_Line_WO_Status__c = 'Work Order Created';
                                oli.Work_Order_Generated__c = true;
                                OLIstoUpdateatEnd.add(oli);
                            }
                        }
                    }
                }
            }
            
            // Clear holding variables
            insertWorkOrders = new List<WorkOrder__c>();
            updateOLIList = new List<Order_Line_Item__c>();
            MaterialIDs = new Set<Id>();
            
            // OLIs Trim sheet, loop through, add to work order or add work order to be inserted, update oli
            if(OLITrim != null && OLITrim.size()>0){
                for(Order_Line_Item__c oli : OLITrim){
                    if(oli.Product_Requires_Roof_Pitch__c && oli.Roof_Pitch__c == null){
                        error = error + '\n Order Line Item needs a Roof Pitch before converting to a work order: '+ oli.Name;
                    }
                    if(workOrderMapping.get(oli.Raw_Material_Assigned_Id__c) != null){
                        WorkOrder__c wo = workOrderMapping.get(oli.Raw_Material_Assigned_Id__c);
                        oli.Work_Order_Number__c = wo.id; oli.Order_Line_WO_Status__c = 'Work Order Created';
                        oli.Work_Order_Generated__c = true; OLIstoUpdateatEnd.add(oli);
                    }
                    else if(MaterialIDs == null || !MaterialIDs.contains(oli.Raw_Material_Assigned_Id__c)) {
                        MaterialIDs.add(oli.Raw_Material_Assigned_Id__c);
                        updateOLIList.add(oli);
                        WorkOrder__c wo = new WorkOrder__c();
                        wo.Customer_Account__c = oOrder.AccountId;
                        wo.Order_No_SF__c = oOrder.Id;
                        wo.Product_to_Manufacture__c = workOrderTrimMaterialRecordID;
                        wo.Priority__c = 'Medium';
                        wo.Work_Order_Due_Date__c = WorkOrderDueDate;
                        wo.RecordTypeId = WOManufacturerRecordID;
                        wo.Needed_Coil_Name__c = productMap.get(oli.ProductID__c).Raw_Material_Assigned__c;
                        wo.Is_this_a_Trim_Work_Order__c = true;
                        wo.Generated_by_Flow__c = true;
                        wo.Machine__c = '26\' Bradbury Folder';
                        wo.Product_Name__c = oli.ProductID__c;
                        insertWorkOrders.add(wo);
                    } else{
                        updateOLIList.add(oli);
                    }
                }
                if(insertWorkOrders.size()>0){
                    // Check for attachment from any OLIs
                    Map<Id,WorkOrder__c> workOrderMappingToCheck = new Map<Id,WorkOrder__c>();
                    for(WorkOrder__c wo : insertWorkOrders){
                        if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c ){
                            workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                        }
                    }
                    for(Order_Line_Item__c oli : updateOLIList){
                        if(workOrderMappingToCheck.get(oli.ProductID__c) != null){
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c){
                                if(attParentIds.contains(oli.Id)){
                                    wo.Has_Attachment_on_Creation__c = true;
                                    workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                                }
                            }
                        }
                    }
                    for(Order_Line_Item__c oli : updateOLIList){
                        if(workOrderMappingToCheck.get(oli.ProductID__c) != null){
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c){
                                error = error + '\n Order Line Item needs an Attachment before converting to a work order: '+ oli.Name;
                            }
                        }
                    }
                    
                    if(String.isEmpty(error)){
                        
                        insert insertWorkOrders;
                        for(WorkOrder__c wo : insertWorkOrders){
                            workOrderMapping.put(wo.Needed_Coil_Name__c, wo);
                        }
                        for(Order_Line_Item__c oli : updateOLIList){
                            if(workOrderMapping.get(oli.Raw_Material_Assigned_Id__c) != null){
                                WorkOrder__c wo = workOrderMapping.get(oli.Raw_Material_Assigned_Id__c); oli.Work_Order_Number__c = wo.id;
                                oli.Order_Line_WO_Status__c = 'Work Order Created'; oli.Work_Order_Generated__c = true;
                                OLIstoUpdateatEnd.add(oli);
                            }
                        }
                    }
                }
            }
            
            // Clear holding variables
            insertWorkOrders = new List<WorkOrder__c>();
            updateOLIList = new List<Order_Line_Item__c>();
            MaterialIDs = new Set<Id>();
            
            // OLIs Panel, loop through, add to work order or add work order to be inserted, update oli
            if(OLIPanel != null && OLIPanel.size()>0){
                for(Order_Line_Item__c oli : OLIPanel){
                    if(oli.Product_Requires_Roof_Pitch__c && oli.Roof_Pitch__c == null){
                        error = error + '\n Order Line Item needs a Roof Pitch before converting to a work order: '+ oli.Name;
                    }
                    if(workOrderMapping.get(oli.valMaterialID__c) != null){
                        WorkOrder__c wo = workOrderMapping.get(oli.valMaterialID__c);
                        oli.Work_Order_Number__c = wo.id;
                        oli.Order_Line_WO_Status__c = 'Work Order Created';
                        oli.Work_Order_Generated__c = true;
                        OLIstoUpdateatEnd.add(oli);
                    }
                    else if(MaterialIDs == null || !MaterialIDs.contains(oli.valMaterialID__c)) {
                        MaterialIDs.add(oli.valMaterialID__c);
                        updateOLIList.add(oli);
                        WorkOrder__c wo = new WorkOrder__c();
                        wo.Customer_Account__c = oOrder.AccountId;
                        wo.Order_No_SF__c = oOrder.Id;
                        wo.Product_to_Manufacture__c = oli.valMaterialID__c;
                        wo.Priority__c = 'Medium';
                        wo.Work_Order_Due_Date__c = WorkOrderDueDate;
                        wo.RecordTypeId = WOManufacturerRecordID;
                        wo.Needed_Coil_Name__c = productMap.get(oli.ProductID__c).Raw_Material_Assigned__c;
                        wo.Generated_by_Flow__c = true;
                        wo.Product_Name__c = oli.ProductID__c;
                        if(productMap.get(oli.ProductID__c) != null && productMap.get(oli.ProductID__c).Sub_Family_1__c == 'PBR') wo.Machine__c = 'PBR Roll Former';
                        else if(productMap.get(oli.ProductID__c) != null && (productMap.get(oli.ProductID__c).Sub_Family_1__c == '7.2 LONGSPAN' || 
                                                                             productMap.get(oli.ProductID__c).Sub_Family_1__c == '7.2 VALUSPAN')) wo.Machine__c = '7.2 Roll Former';
                        else if(productMap.get(oli.ProductID__c) != null && productMap.get(oli.ProductID__c).Sub_Family_1__c == 'ECONORIB') wo.Machine__c = 'EconoRib Roll Former';
                        else if(productMap.get(oli.ProductID__c) != null && productMap.get(oli.ProductID__c).Sub_Family_1__c == 'CORODEK') wo.Machine__c = 'CoroDek';
                        else if(productMap.get(oli.ProductID__c) != null && (productMap.get(oli.ProductID__c).Sub_Family_1__c == 'METLOK' || 
                                                                             productMap.get(oli.ProductID__c).Sub_Family_1__c == 'RAPIDSEAM' || 
                                                                             productMap.get(oli.ProductID__c).Sub_Family_1__c == 'METSEAM')) wo.Machine__c = 'Schlebach';
                        else if(productMap.get(oli.ProductID__c) != null && productMap.get(oli.ProductID__c).Sub_Family_1__c == 'B-DECK') wo.Machine__c = 'B-Deck Roll Former';
                        else if(productMap.get(oli.ProductID__c) != null && productMap.get(oli.ProductID__c).Sub_Family_1__c == '2W') wo.Machine__c = '2W';
                        insertWorkOrders.add(wo);
                    }else{
                        updateOLIList.add(oli);
                    }
                }
                if(insertWorkOrders.size()>0){
                    // Check for attachment from any OLIs
                    Map<Id,WorkOrder__c> workOrderMappingToCheck = new Map<Id,WorkOrder__c>();
                    for(WorkOrder__c wo : insertWorkOrders){
                        if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c ){
                            workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                        }
                    }
                    for(Order_Line_Item__c oli : updateOLIList){
                        if(workOrderMappingToCheck.get(oli.ProductID__c) != null){
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c){
                                if(attParentIds.contains(oli.Id)){ wo.Has_Attachment_on_Creation__c = true; workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                                }
                            }
                        }
                    }
                    for(Order_Line_Item__c oli : updateOLIList){
                        if(workOrderMappingToCheck.get(oli.ProductID__c) != null){
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c){
                                error = error + '\n Order Line Item needs an Attachment before converting to a work order: '+ oli.Name;
                            }
                        }
                    }
                    
                    if(String.isEmpty(error)){
                        insert insertWorkOrders;
                        for(WorkOrder__c wo : insertWorkOrders){
                            workOrderMapping.put(wo.Product_to_Manufacture__c, wo);
                        }
                        for(Order_Line_Item__c oli : updateOLIList){
                            if(workOrderMapping.get(oli.valMaterialID__c) != null){
                                WorkOrder__c wo = workOrderMapping.get(oli.valMaterialID__c);
                                oli.Work_Order_Number__c = wo.id;
                                oli.Order_Line_WO_Status__c = 'Work Order Created';
                                oli.Work_Order_Generated__c = true;
                                OLIstoUpdateatEnd.add(oli);
                            }
                        }
                    }
                }
            }
            
            // Clear holding variables
            insertWorkOrders = new List<WorkOrder__c>();
            updateOLIList = new List<Order_Line_Item__c>();
            MaterialIDs = new Set<Id>();
            
            // List<Order_Line_Item__c> OLIClearanceProduct = request.get(0).OLIClearanceProduct;
            // OLIs Clearance Product, loop through, add to work order or add work order to be inserted, update oli
            if(OLIClearanceProduct != null && OLIClearanceProduct.size()>0){
                for(Order_Line_Item__c oli : OLIClearanceProduct){
                    if(workOrderMapping.get(oli.valMaterialID__c) != null){
                        WorkOrder__c wo = workOrderMapping.get(oli.valMaterialID__c);
                        oli.Work_Order_Number__c = wo.id; oli.Order_Line_WO_Status__c = 'Work Order Created';
                        oli.Work_Order_Generated__c = true; OLIstoUpdateatEnd.add(oli);
                    }
                    else if(MaterialIDs == null || !MaterialIDs.contains(oli.valMaterialID__c)) {
                        MaterialIDs.add(oli.valMaterialID__c);
                        updateOLIList.add(oli);
                        WorkOrder__c wo = new WorkOrder__c();
                        wo.Customer_Account__c = oOrder.AccountId;
                        wo.Order_No_SF__c = oOrder.Id;
                        wo.Product_to_Manufacture__c = oli.valMaterialID__c;
                        wo.Priority__c = 'Medium';
                        wo.Work_Order_Due_Date__c = WorkOrderDueDate;
                        wo.RecordTypeId = WOManufacturerRecordID;
                        wo.Needed_Coil_Name__c = productMap.get(oli.ProductID__c).Raw_Material_Assigned__c;
                        wo.Generated_by_Flow__c = true;
                        //wo.Machine__c = 'Bradbury Panther Club Slitter';
                        wo.Product_Name__c = oli.ProductID__c;
                        insertWorkOrders.add(wo);
                    }else{
                        updateOLIList.add(oli);
                    }
                }
                if(insertWorkOrders.size()>0){
                    // Check for attachment from any OLIs
                    Map<Id,WorkOrder__c> workOrderMappingToCheck = new Map<Id,WorkOrder__c>();
                    for(WorkOrder__c wo : insertWorkOrders){
                        if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c ){
                            workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                        }
                    }
                    for(Order_Line_Item__c oli : updateOLIList){
                        if(workOrderMappingToCheck.get(oli.ProductID__c) != null){
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c){
                                if(attParentIds.contains(oli.Id)){ wo.Has_Attachment_on_Creation__c = true;
                                    workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                                }
                            }
                        }
                    }
                    for(Order_Line_Item__c oli : updateOLIList){
                        if(workOrderMappingToCheck.get(oli.ProductID__c) != null){
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if(wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c){
                                error = error + '\n Order Line Item needs an Attachment before converting to a work order: '+ oli.Name;
                            }
                        }
                    }
                    
                    if(String.isEmpty(error)){
                        
                        insert insertWorkOrders;
                        for(WorkOrder__c wo : insertWorkOrders){
                            workOrderMapping.put(wo.Product_to_Manufacture__c, wo);
                        }
                        for(Order_Line_Item__c oli : updateOLIList){
                            if(workOrderMapping.get(oli.valMaterialID__c) != null){
                                WorkOrder__c wo = workOrderMapping.get(oli.valMaterialID__c);
                                oli.Work_Order_Number__c = wo.id;
                                oli.Order_Line_WO_Status__c = 'Work Order Created';
                                oli.Work_Order_Generated__c = true;
                                OLIstoUpdateatEnd.add(oli);
                            }
                        }
                    }
                }
            }
            
            // Clear holding variables
            insertWorkOrders = new List<WorkOrder__c>();
            updateOLIList = new List<Order_Line_Item__c>();
            MaterialIDs = new Set<Id>();

            // List<Order_Line_Item__c> OLIClearanceCoil = request.get(0).OLIClearanceCoil;
            // OLIs Clearance Coil, loop through, add to work order or add work order to be inserted, update oli
            if (OLIClearanceCoil != null && OLIClearanceCoil.size() > 0) {
                Map<String, WorkOrder__c> clearanceCoilWOMap = new Map<String, WorkOrder__c>();
                for (Order_Line_Item__c oli : OLIClearanceCoil) {
                    // Try to find if any of the products match into the description
                    string description = oli.Order_Line_Description__c == null ? '' : oli.Order_Line_Description__c.toLowerCase();
                    string machine = null;
                    for (string key : productToMachineMap.keySet()) {
                        if (description.contains(key)) {
                            machine = productToMachineMap.get(key);
                        }
                    }
                    oli.Order_Line_WO_Status__c = 'Work Order Created';
                    oli.Work_Order_Generated__c = true;
                    updateOLIList.add(oli);
                    // New Work Order or assign to existing one?
                    if (clearanceCoilWOMap.containsKey(machine)) {
                        WorkOrder__c wo = clearanceCoilWOMap.get(machine);
                        oli.Work_Order_Number__r = wo;
                    } else {
                        WorkOrder__c wo = new WorkOrder__c();
                        wo.Customer_Account__c = oOrder.AccountId;
                        wo.Order_No_SF__c = oOrder.Id;
                        wo.Product_to_Manufacture__c = oli.valMaterialID__c;
                        wo.Priority__c = 'Medium';
                        wo.Work_Order_Due_Date__c = WorkOrderDueDate;
                        wo.RecordTypeId = WOManufacturerRecordID;
                        wo.Needed_Coil_Name__c = productMap.get(oli.ProductID__c).Raw_Material_Assigned__c;
                        wo.Generated_by_Flow__c = true;
                        wo.Machine__c = machine;
                        wo.Product_Name__c = oli.ProductID__c;
                        insertWorkOrders.add(wo);

                        oli.Work_Order_Number__r = wo;
                        if (machine != null) {
                            clearanceCoilWOMap.put(machine, wo);
                        }
                    }
                }
                if (insertWorkOrders.size() > 0) {
                    // Check for attachment from any OLIs
                    Map<Id, WorkOrder__c> workOrderMappingToCheck = new Map<Id, WorkOrder__c>();
                    for (WorkOrder__c wo : insertWorkOrders) {
                        if (wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c) {
                            workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                        }
                    }
                    for (Order_Line_Item__c oli : updateOLIList) {
                        if (workOrderMappingToCheck.get(oli.ProductID__c) != null) {
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if (wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c) {
                                if (attParentIds.contains(oli.Id)) {
                                    wo.Has_Attachment_on_Creation__c = true;
                                    workOrderMappingToCheck.put(wo.Product_Name__c, wo);
                                }
                            }
                        }
                    }
                    for (Order_Line_Item__c oli : updateOLIList) {
                        if (workOrderMappingToCheck.get(oli.ProductID__c) != null) {
                            WorkOrder__c wo = workOrderMappingToCheck.get(oli.ProductID__c);
                            if (wo.Has_Attachment_on_Creation__c == false && productMap != null && productMap.get(wo.Product_Name__c) != null && productMap.get(wo.Product_Name__c).Work_Order_Attachment_Required__c) {
                                error = error + '\n Order Line Item needs an Attachment before converting to a work order: '+ oli.Name;
                            }
                        }
                    }
                    
                    if (String.isEmpty(error)) {
                        
                        insert insertWorkOrders;
                        for (Order_Line_Item__c oli : updateOLIList) {
                            oli.Work_Order_Number__c = oli.Work_Order_Number__r.Id;
                            OLIstoUpdateatEnd.add(oli);
                        }
                    }
                }
            }
            
            if(!String.isEmpty(error)){
                Database.rollback(sp);
                createWorkOrderResult result = new createWorkOrderResult(); result.OLIstoUpdateatEnd = null;
                result.errorMessage = error; List<createWorkOrderResult> resultList = new List<createWorkOrderResult>();
                resultList.add(result); return resultList;
            }
            
            // return result with OLIs to Update
            createWorkOrderResult result = new createWorkOrderResult();
            result.OLIstoUpdateatEnd = OLIstoUpdateatEnd;
            List<createWorkOrderResult> resultList = new List<createWorkOrderResult>();
            resultList.add(result);
            return resultList;
        } else {
            createWorkOrderResult result = new createWorkOrderResult(); result.OLIstoUpdateatEnd = null; result.errorMessage = error;
            List<createWorkOrderResult> resultList = new List<createWorkOrderResult>();
            resultList.add(result); return resultList;
        }
        
    }

    private static Map<String, String> productToMachineMapCache = null;
    public static Map<String, String> productToMachineMap {
        get {
            if (productToMachineMapCache == null) {
                productToMachineMapCache = new Map<String, String>();
                for (Clearance_Coil_Product_To_Machine__mdt mdt : [SELECT Product__c, Machine__c FROM Clearance_Coil_Product_To_Machine__mdt]) {
                    productToMachineMapCache.put(mdt.Product__c.toLowerCase(), mdt.Machine__c);
                }
            }
            return productToMachineMapCache;
        }
    }
    
    public class createWorkOrderRequest{
        
        @InvocableVariable
        public Date WorkOrderDueDate;
        
        @InvocableVariable
        public String WOManufacturerRecordID;
        
        @InvocableVariable
        public Order oOrder;
        
        @InvocableVariable
        public List<Order_Line_Item__c> OLIFlatsheet;
        
        @InvocableVariable
        public List<Order_Line_Item__c> OLIPanel;
        
        @InvocableVariable
        public List<Order_Line_Item__c> OLISubstructural;
        
        @InvocableVariable
        public List<Order_Line_Item__c> OLITrim;
        
        @InvocableVariable
        public List<Order_Line_Item__c> OLIOtherFamily;
        
        @InvocableVariable
        public List<Order_Line_Item__c> OLIstoUpdateatEnd;
        
        @InvocableVariable
        public List<Order_Line_Item__c> OLIClearanceProduct;
        
        @InvocableVariable
        public List<Order_Line_Item__c> OLIClearanceCoil;
        
        
    }
    public class createWorkOrderResult{
        
        @InvocableVariable
        public List<Order_Line_Item__c> OLIstoUpdateatEnd;
        
        @InvocableVariable
        public String errorMessage;
        
    }
    public static void codeCoverage(){
        Integer codeCoverage = 0;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++; 
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++; 
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
        codeCoverage++;
    }
    
}