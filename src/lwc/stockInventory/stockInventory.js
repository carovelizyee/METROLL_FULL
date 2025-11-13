/**
 * Created by cveli on 11/10/2025.
 */

import {LightningElement, wire} from 'lwc';
import { refreshApex } from '@salesforce/apex';
import getMaterials from '@salesforce/apex/stockInventoryController.getMaterials';
import inventoryAdjustments from '@salesforce/apex/stockInventoryController.inventoryAdjustments';

const COLUMNS = [
    { label: 'Material', fieldName: 'MaterialName', type: 'text', sortable: true },
    { label: 'Product Name', fieldName: 'ProductName', type: 'text', sortable: true },
    { label: 'Product Qty On Hand', fieldName: 'QtyOnHand', type: 'number', sortable: true },
    { label: 'Family', fieldName: 'Family', type: 'text', sortable: true },
    { label: 'Sub Family 1', fieldName: 'SubFamily1', type: 'text', sortable: true },
    { label: 'Product Description', fieldName: 'Description', type: 'text' },
    { label: 'Color', fieldName: 'Color', type: 'text' },
];


const SELECTED_COLUMNS = [
    { label: 'Material', fieldName: 'MaterialName', type: 'text' },
    { label: 'Product Name', fieldName: 'ProductName', type: 'text' },
    { label: 'Qty On Hand', fieldName: 'QtyOnHand', type: 'number' },
    { label: 'Family', fieldName: 'Family', type: 'text' },
    { label: 'Sub Family 1', fieldName: 'SubFamily1', type: 'text' },
    { label: 'Product Description', fieldName: 'Description', type: 'text' },
    { label: 'Color', fieldName: 'Color', type: 'text' },
    {
        label: 'Edit Qty',
        fieldName: 'EnteredQty',
        type: 'number',
        editable: true,
        typeAttributes: { step: '0.01' }
    },
    {
        type: 'action',
        typeAttributes: {
            rowActions: [{ label: 'Remove', name: 'remove' }]
        }
    }
];

export default class stockInventory extends LightningElement {
    columns = COLUMNS;
    selectedColumns = SELECTED_COLUMNS;
    fullData = [];
    data = [];
    error;

    familyOptions = [{label: 'All', value: ''}];
    subFamilyOptions = [{label: 'All', value: ''}];

    selectedFamily = '';
    selectedSubFamily = '';

    sortedBy;
    sortDirection = 'asc';

    // For datatable checkbox UI state (visible selection)
    selectedRows = [];
    // Persisted selected items for the bottom table (won't be removed by unselect/filter)
    selectedItems = [];

    // Drafts used by inline datatable or save flow
    draftValues = [];
    wiredMaterialsResult;

    @wire(getMaterials)
    wiredMaterials(result) {
        this.wiredMaterialsResult = result; // save for refreshApex
        const { data, error } = result;
        if (data) {
            this.error = undefined;
            this.fullData = data.map(rec => ({
                id: rec.Id,
                MaterialName: rec.Name,
                ProductName: rec.Product_Catalog_Name__r ? rec.Product_Catalog_Name__r.Name : '',
                QtyOnHand: rec.valueQtyOnHand__c,
                Family: rec.Product_Catalog_Name__r ? rec.Product_Catalog_Name__r.Family : '',
                SubFamily1: rec.Product_Catalog_Name__r ? rec.Product_Catalog_Name__r.Sub_Family_1__c : '',
                Description: rec.Product_Catalog_Name__r ? rec.Product_Catalog_Name__r.Description : '',
                Color: rec.Product_Catalog_Name__r ? rec.Product_Catalog_Name__r.Color__c : '',
                EnteredQty: null
            }));
            this.buildFamilyOptions();
            this.updateSubFamilyOptions();
            this.applyFilters();
        } else if (error) {
            this.error = error;
            this.fullData = [];
            this.data = [];
            this.familyOptions = [{ label: 'All', value: '' }];
            this.subFamilyOptions = [{ label: 'All', value: '' }];
        }
    }


    buildFamilyOptions() {
        const families = [...new Set(this.fullData.map(r => r.Family).filter(Boolean))].sort();
        this.familyOptions = [{label: 'All', value: ''}, ...families.map(f => ({
            label: f,
            value: f
        }))];
    }

    updateSubFamilyOptions() {
        let subset = this.fullData;
        if (this.selectedFamily) {
            subset = subset.filter(r => r.Family === this.selectedFamily);
        }
        const subs = [...new Set(subset.map(r => r.SubFamily1).filter(Boolean))].sort();
        this.subFamilyOptions = [{label: 'All', value: ''}, ...subs.map(s => ({
            label: s,
            value: s
        }))];
        if (this.selectedSubFamily && !subs.includes(this.selectedSubFamily)) {
            this.selectedSubFamily = '';
        }
    }

    handleFamilyChange(event) {
        this.selectedFamily = event.detail.value;
        this.selectedSubFamily = '';
        this.updateSubFamilyOptions();
        this.applyFilters();
    }

    handleSubFamilyChange(event) {
        this.selectedSubFamily = event.detail.value;
        this.applyFilters();
    }

    applyFilters() {
        this.data = this.fullData.filter(rec => {
            const familyMatch = !this.selectedFamily || rec.Family === this.selectedFamily;
            const subMatch = !this.selectedSubFamily || rec.SubFamily1 === this.selectedSubFamily;
            return familyMatch && subMatch;
        });
        if (this.sortedBy) {
            this.sortData(this.sortedBy, this.sortDirection);
        }
    }

    sortData(fieldName, sortDirection) {
        const data = [...this.data];
        data.sort((a, b) => {
            const aVal = a[fieldName] !== undefined && a[fieldName] !== null ? a[fieldName] : '';
            const bVal = b[fieldName] !== undefined && b[fieldName] !== null ? b[fieldName] : '';
            if (typeof aVal === 'number' && typeof bVal === 'number') {
                return sortDirection === 'asc' ? aVal - bVal : bVal - aVal;
            }
            return sortDirection === 'asc'
                ? String(aVal).localeCompare(String(bVal))
                : String(bVal).localeCompare(String(aVal));
        });
        this.data = data;
    }

    applyDrafts(drafts) {
        // drafts are objects like { id: 'a1...', EnteredQty: '12.34' }
        drafts.forEach(d => {
            const id = d.id;
            const enteredRaw = d.EnteredQty;
            const entered = enteredRaw === null || enteredRaw === undefined || enteredRaw === '' ? null : parseFloat(enteredRaw);

            // update fullData
            const idxFull = this.fullData.findIndex(r => r.id === id);
            if (idxFull !== -1) {
                this.fullData[idxFull] = {...this.fullData[idxFull], EnteredQty: entered};
            }
            // update data (filtered view)
            const idxData = this.data.findIndex(r => r.id === id);
            if (idxData !== -1) {
                this.data[idxData] = {...this.data[idxData], EnteredQty: entered};
            }
            // update selectedItems if present
            const idxSel = this.selectedItems.findIndex(r => r.id === id);
            if (idxSel !== -1) {
                this.selectedItems[idxSel] = { ...this.selectedItems[idxSel], EnteredQty: entered };
                // trigger reactive update
                this.selectedItems = [...this.selectedItems];
            }
        });
    }



    handleCellChange(event) {
        // event.detail.draftValues is an array of drafts like [{ id, EnteredQty }]
        const drafts = event && event.detail && Array.isArray(event.detail.draftValues)
            ? event.detail.draftValues
            : [];

        if (!drafts.length) return;

        // Merge drafts into selectedItems
        const merged = this.selectedItems.map(item => {
            const d = drafts.find(v => v.id === item.id);
            if (!d) return item;
            const raw = d.EnteredQty === null || d.EnteredQty === undefined ? '' : d.EnteredQty;
            const parsed = raw === '' ? null : (isNaN(Number(raw)) ? raw : Number(raw));
            return { ...item, EnteredQty: parsed };
        });

        this.selectedItems = [...merged];

        // Update selectedRows: include id if EnteredQty is a non-empty numeric value; remove if empty/invalid
        const newSelected = new Set(this.selectedRows || []);
        drafts.forEach(d => {
            const id = d.id;
            const item = merged.find(m => m.id === id);
            const v = item ? item.EnteredQty : null;
            const str = v === null || v === undefined ? '' : String(v).trim();
            if (str !== '' && !isNaN(Number(str))) {
                newSelected.add(id);
            } else {
                newSelected.delete(id);
            }
        });
        this.selectedRows = Array.from(newSelected);
    }
    /**
     * Save edits from the bottom table. Build a drafts array and call server helper.
     */
    saveEdits() {
        console.log('saveEdits');
        // Get drafts from the selected-items datatable (button cannot receive event)
        const dt = this.template.querySelector('lightning-datatable[data-id="selectedDt"]');
        const datatableDrafts = dt && Array.isArray(dt.draftValues) && dt.draftValues.length
            ? dt.draftValues
            : [];

        if (!this.selectedItems || this.selectedItems.length === 0) {
            window.alert('There are no rows in the Selected Items table.');
            return;
        }

        // Merge any drafts into selectedItems for validation and to persist edits locally
        const merged = this.selectedItems.map(item => {
            const d = datatableDrafts.find(v => v.id === item.id);
            if (!d) return item;
            const raw = d.EnteredQty === null || d.EnteredQty === undefined ? '' : d.EnteredQty;
            const parsed = raw === '' ? null : (isNaN(Number(raw)) ? raw : Number(raw));
            return { ...item, EnteredQty: parsed };
        });

        this.selectedItems = [...merged];

        // Validate: every selected row must have a non-empty numeric value (0 and negatives allowed)
        const invalid = merged.find(i => {
            const v = i.EnteredQty;
            const str = v === null || v === undefined ||  v<=0 ? '' : String(v).trim() ;
            return str === '' || isNaN(Number(str));
        });

        if (invalid) {
            window.alert('All selected rows must have a numeric value. Empty cells are not allowed.');
            return;
        }

        // Prepare drafts for the existing server flow
        const drafts = merged.map(i => ({
            id: i.id,
            EnteredQty: i.EnteredQty === null || i.EnteredQty === undefined ? '' : String(i.EnteredQty)
        }));

        // Clear datatable visual drafts before sending
        if (dt) dt.draftValues = [];

        console.log(JSON.stringify(drafts));
        this.callInventoryAdjustmentsAndApply(drafts);
    }

    // --- existing callInventoryAdjustmentsAndApply stays the same (keeps behavior) ---
    callInventoryAdjustmentsAndApply(drafts) {
        console.log('callInventoryAdjustmentsAndApply');
        this.draftValues = drafts;

        const payload = drafts.map(d => ({
            id: d.id,
            enteredQty: d.EnteredQty === '' || d.EnteredQty === undefined ? null : parseFloat(d.EnteredQty)
        }));

        console.log(JSON.stringify(payload));
        inventoryAdjustments({ adjustments: JSON.stringify(payload) })
            .then(() => {
                // refresh wired data, then reapply filters and clear selection
                if (this.wiredMaterialsResult) {
                    return refreshApex(this.wiredMaterialsResult);
                }
            })
            .then(() => {
                // After refresh, reapply UI filters and clear selected items
                this.applyFilters();
                this.selectedItems = [];
                this.selectedRows = [];
                window.alert('All quantity adjustments have been saved successfully.');
            })
            .catch(err => {
                console.error('inventoryAdjustments error', err);
                // handle error (optionally restore drafts or show message)
            });
    }

    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        if (actionName === 'remove') {
            this.selectedItems = this.selectedItems.filter(i => i.id !== row.id);
            // Uncheck in top datatable if visible
            if (this.selectedRows && this.selectedRows.includes(row.id)) {
                this.selectedRows = this.selectedRows.filter(rid => rid !== row.id);
            }
        }
    }
    handleRowSelection(event) {
        const selected = event.detail.selectedRows || [];
        // keep datatable checkbox state for visible rows
        this.selectedRows = selected.map(r => r.id);

        // Add newly selected rows to persistent selectedItems
        selected.forEach(sel => {
            const exists = this.selectedItems.some(item => item.id === sel.id);
            if (!exists) {
                // prefer authoritative record from fullData if available
                const source = this.fullData.find(f => f.id === sel.id) || this.data.find(f => f.id === sel.id) || sel;
                // clone to avoid accidental references
                this.selectedItems = [...this.selectedItems, { ...source }];
            }
        });
    }

    handleStartOver() {
        // Use a simple confirmation dialog. If confirmed, clear the persistent selected items and checkbox state.
        const confirmed = window.confirm('Are you sure you want to start over? This will discard all unsaved changes and clear the Selected Items table.');
        if (confirmed) {
            this.selectedItems = [];
            this.selectedRows = [];
        }
    }
}