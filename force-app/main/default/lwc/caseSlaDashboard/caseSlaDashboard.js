import { LightningElement, wire } from 'lwc';
import getDashboard from '@salesforce/apex/CaseSlaDashboardController.getDashboard';

const COLUMNS = [
    { label: 'Case', fieldName: 'CaseNumber', type: 'text' },
    { label: 'Subject', fieldName: 'Subject', type: 'text' },
    { label: 'Priority', fieldName: 'Priority', type: 'text' },
    { label: 'Status', fieldName: 'Status', type: 'text' },
    { label: 'Owner', fieldName: 'ownerName', type: 'text' },
    {
        label: 'Resolution Due',
        fieldName: 'Resolution_Due__c',
        type: 'date',
        typeAttributes: {
            year: 'numeric',
            month: 'short',
            day: '2-digit',
            hour: '2-digit',
            minute: '2-digit'
        }
    }
];

export default class CaseSlaDashboard extends LightningElement {
    columns = COLUMNS;

    @wire(getDashboard)
    summary;

    get isLoading() {
        return !this.summary.data && !this.summary.error;
    }

    get hasCases() {
        return Boolean(this.summary.data?.attentionCases?.length);
    }

    get rows() {
        return (this.summary.data?.attentionCases || []).map((record) => ({
            ...record,
            ownerName: record.Owner?.Name || 'Unassigned'
        }));
    }
}