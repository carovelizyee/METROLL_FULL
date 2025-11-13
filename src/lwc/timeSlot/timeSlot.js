import { LightningElement, api, track} from 'lwc';
import UNAVAILABILITY_IMG from "@salesforce/resourceUrl/unavailabilityImage";
import checkOperatorRole from "@salesforce/apex/ProductionScheduleController.checkOperatorRole";

import hasPermission from "@salesforce/customPermission/ProductionScheduleAdminView";

export default class TimeSlot extends LightningElement {

    @track isOperator;
    _timeSlot;
    @api set timeSlot(value) {
        this.checkOperatorRole();
        this._timeSlot = value;
    }
    get timeSlot() {
        return this._timeSlot;
    }

    get checkPermission() {
        return hasPermission;
    }

    get scheduleStyle() {
        let style = 'background:' + this.timeSlot.scheduling.color + ';';
        //
        if(this.timeSlot.isFirstSlot) style += 'border-radius: 15px 0px 0px 15px;';
        if(this.timeSlot.isLastSlot) style += 'border-radius: 0px 15px 15px 0px;';

        if(this.timeSlot.hasError || this.timeSlot.isnew) { // TODO
            style += 'border-top: solid #ed2d2d 3px; border-bottom: solid #ed2d2d 3px;';
            if(this.timeSlot.isFirstSlot) style += 'border-left: solid #ed2d2d 3px;';
            if(this.timeSlot.isLastSlot) style += 'border-right: solid #ed2d2d 3px;';
        } else if(this.timeSlot.completed) { // TODO
            style += 'border-top: solid #2ded2d 3px; border-bottom: solid #2ded2d 3px;';
            if(this.timeSlot.isFirstSlot) style += 'border-left: solid #2ded2d 3px;';
            if(this.timeSlot.isLastSlot) style += 'border-right: solid #2ded2d 3px;';
        } else if(this.timeSlot.inprogress) { // TODO
            style += 'border-top: solid #eded2d 3px; border-bottom: solid #eded2d 3px;';
            if(this.timeSlot.isFirstSlot) style += 'border-left: solid #eded2d 3px;';
            if(this.timeSlot.isLastSlot) style += 'border-right: solid #eded2d 3px;';
        }
        return style;

    }

    checkOperatorRole() {
        if(this.checkPermission) {
            this.isOperator = false;
        } else {
            this.isOperator = true;
        }

    }

    showSchedulingModal(event) {
        this.dispatchEvent(
            new CustomEvent("showschedulingmodal", {
                detail: {
                    scheduleId: event.target.dataset.id
                },
                bubbles: true,
                composed: true
            })
        );
    }

    handleValidation(event) {
        this.dispatchEvent(
            new CustomEvent("validation", {
                detail: {
                    scheduleId: event.target.dataset.id 
                },
                bubbles: true,
                composed: true
            })
        );
    }

    get unavailability() {
        return `background-color: #5c5a5a;z-index:2; width:100%;height:4rem;`;
        //return `background: url(${UNAVAILABILITY_IMG}), rgb(157 132 132 / 40%);; background-blend-mode: color; background-size: 500%;z-index:1; width: ${100/15}%; height: 4rem;`;
    }
}