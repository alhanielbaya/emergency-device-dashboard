import type { User, Device, Alert, LogEntry } from '../types';

export const mockUsers: User[] = [
  {
    id: 'u1',
    name: 'Margaret Johnson',
    email: 'margaret.j@email.com',
    phone: '(555) 123-4567',
    address: '123 Oak Street, Springfield, IL 62701',
    dateOfBirth: '1945-03-15',
    lockboxCode: 'KLB-4521',
    emergencyContacts: [
      {
        id: 'ec1',
        name: 'Robert Johnson',
        relationship: 'Son',
        phone: '(555) 234-5678',
        email: 'r.johnson@email.com'
      },
      {
        id: 'ec2',
        name: 'Susan Williams',
        relationship: 'Daughter',
        phone: '(555) 345-6789'
      }
    ],
    medicalConditions: ['Heart Disease', 'Diabetes Type 2', 'Hypertension'],
    medications: ['Lisinopril 10mg', 'Metformin 500mg', 'Aspirin 81mg'],
    notes: 'Mild hearing impairment. Uses reading glasses. Prefers morning calls.'
  },
  {
    id: 'u2',
    name: 'Harold Thompson',
    email: 'h.thompson@email.com',
    phone: '(555) 234-5678',
    address: '456 Maple Avenue, Springfield, IL 62702',
    dateOfBirth: '1950-07-22',
    lockboxCode: 'KLB-7834',
    emergencyContacts: [
      {
        id: 'ec3',
        name: 'Linda Thompson',
        relationship: 'Wife',
        phone: '(555) 345-6789'
      }
    ],
    medicalConditions: ['Arthritis', 'COPD'],
    medications: ['Celebrex 200mg', 'Spiriva Inhaler'],
    notes: 'Mobile device user. Frequently travels to visit family.'
  },
  {
    id: 'u3',
    name: 'Dorothy Martinez',
    email: 'd.martinez@email.com',
    phone: '(555) 345-6789',
    address: '789 Pine Road, Springfield, IL 62703',
    dateOfBirth: '1938-11-08',
    lockboxCode: 'KLB-2198',
    emergencyContacts: [
      {
        id: 'ec4',
        name: 'Carlos Martinez',
        relationship: 'Son',
        phone: '(555) 456-7890'
      },
      {
        id: 'ec5',
        name: 'Maria Garcia',
        relationship: 'Daughter',
        phone: '(555) 567-8901'
      }
    ],
    medicalConditions: ['Alzheimers', 'Heart Failure', 'Pacemaker'],
    medications: ['Digoxin 0.125mg', 'Furosemide 40mg', 'Donepezil 10mg'],
    notes: 'Requires immediate response. Pacemaker implanted 2022.'
  },
  {
    id: 'u4',
    name: 'James Wilson',
    email: 'j.wilson@email.com',
    phone: '(555) 456-7890',
    address: '321 Elm Court, Springfield, IL 62704',
    dateOfBirth: '1952-05-30',
    lockboxCode: 'KLB-9056',
    emergencyContacts: [
      {
        id: 'ec6',
        name: 'Patricia Wilson',
        relationship: 'Wife',
        phone: '(555) 567-8901'
      }
    ],
    medicalConditions: ['Parkinsons', 'Diabetes Type 1'],
    medications: ['Carbidopa-Levodopa', 'Insulin Lantus', 'Metformin'],
    notes: 'Tremors affect button pressing. Pendant recommended over wristband.'
  },
  {
    id: 'u5',
    name: 'Helen Brown',
    email: 'h.brown@email.com',
    phone: '(555) 567-8901',
    address: '654 Birch Lane, Springfield, IL 62705',
    dateOfBirth: '1940-09-12',
    lockboxCode: 'KLB-3421',
    emergencyContacts: [
      {
        id: 'ec7',
        name: 'Michael Brown',
        relationship: 'Son',
        phone: '(555) 678-9012',
        email: 'mbrown@email.com'
      }
    ],
    medicalConditions: ['Osteoporosis', 'History of Falls'],
    medications: ['Alendronate 70mg', 'Calcium + Vitamin D'],
    notes: 'High fall risk. Bed sensor installed. Check on daily.'
  }
];

export const mockDevices: Device[] = [
  {
    id: 'd1',
    userId: 'u1',
    userName: 'Margaret Johnson',
    type: 'pendant',
    status: 'online',
    batteryLevel: 78,
    lastHeartbeat: new Date(Date.now() - 120000).toISOString(),
    signalStrength: 'strong'
  },
  {
    id: 'd2',
    userId: 'u2',
    userName: 'Harold Thompson',
    type: 'mobile',
    status: 'online',
    batteryLevel: 45,
    lastHeartbeat: new Date(Date.now() - 60000).toISOString(),
    signalStrength: 'medium'
  },
  {
    id: 'd3',
    userId: 'u3',
    userName: 'Dorothy Martinez',
    type: 'pendant',
    status: 'offline',
    batteryLevel: 12,
    lastHeartbeat: new Date(Date.now() - 3600000).toISOString(),
    signalStrength: 'weak'
  },
  {
    id: 'd4',
    userId: 'u4',
    userName: 'James Wilson',
    type: 'wristband',
    status: 'online',
    batteryLevel: 8,
    lastHeartbeat: new Date(Date.now() - 180000).toISOString(),
    signalStrength: 'strong'
  },
  {
    id: 'd5',
    userId: 'u5',
    userName: 'Helen Brown',
    type: 'pendant',
    status: 'online',
    batteryLevel: 92,
    lastHeartbeat: new Date(Date.now() - 90000).toISOString(),
    signalStrength: 'strong'
  }
];

export const mockAlerts: Alert[] = [
  {
    id: 'a1',
    deviceId: 'd3',
    userId: 'u3',
    userName: 'Dorothy Martinez',
    type: 'offline',
    severity: 'critical',
    message: 'Device offline for more than 1 hour',
    timestamp: new Date(Date.now() - 3600000).toISOString(),
    acknowledged: false
  },
  {
    id: 'a2',
    deviceId: 'd4',
    userId: 'u4',
    userName: 'James Wilson',
    type: 'low_battery',
    severity: 'warning',
    message: 'Device battery critically low (8%)',
    timestamp: new Date(Date.now() - 180000).toISOString(),
    acknowledged: false
  },
  {
    id: 'a3',
    deviceId: 'd1',
    userId: 'u1',
    userName: 'Margaret Johnson',
    type: 'sos',
    severity: 'critical',
    message: 'SOS Alert triggered',
    timestamp: new Date(Date.now() - 300000).toISOString(),
    acknowledged: true,
    acknowledgedBy: 'Dispatch Agent',
    acknowledgedAt: new Date(Date.now() - 240000).toISOString()
  },
  {
    id: 'a4',
    deviceId: 'd2',
    userId: 'u2',
    userName: 'Harold Thompson',
    type: 'heartbeat_timeout',
    severity: 'warning',
    message: 'No heartbeat signal received',
    timestamp: new Date(Date.now() - 600000).toISOString(),
    acknowledged: true,
    acknowledgedBy: 'Admin',
    acknowledgedAt: new Date(Date.now() - 500000).toISOString()
  }
];

export const mockLogs: LogEntry[] = [
  {
    id: 'l1',
    timestamp: new Date(Date.now() - 300000).toISOString(),
    level: 'critical',
    category: 'alert',
    message: 'SOS Alert received from Dorothy Martinez',
    userId: 'u3',
    deviceId: 'd3'
  },
  {
    id: 'l2',
    timestamp: new Date(Date.now() - 240000).toISOString(),
    level: 'info',
    category: 'acknowledge',
    message: 'Alert acknowledged by Dispatch Agent',
    userId: 'u3',
    deviceId: 'd3',
    details: 'Contacting emergency contacts'
  },
  {
    id: 'l3',
    timestamp: new Date(Date.now() - 180000).toISOString(),
    level: 'warning',
    category: 'device',
    message: 'Low battery alert: James Wilson device at 8%',
    userId: 'u4',
    deviceId: 'd4'
  },
  {
    id: 'l4',
    timestamp: new Date(Date.now() - 600000).toISOString(),
    level: 'warning',
    category: 'device',
    message: 'Heartbeat timeout for Harold Thompson device',
    userId: 'u2',
    deviceId: 'd2'
  },
  {
    id: 'l5',
    timestamp: new Date(Date.now() - 500000).toISOString(),
    level: 'info',
    category: 'acknowledge',
    message: 'Alert acknowledged by Admin',
    userId: 'u2',
    deviceId: 'd2',
    details: 'Device checked - working normally'
  },
  {
    id: 'l6',
    timestamp: new Date(Date.now() - 3600000).toISOString(),
    level: 'error',
    category: 'device',
    message: 'Device offline: Dorothy Martinez',
    userId: 'u3',
    deviceId: 'd3',
    details: 'No connection for 1+ hour'
  }
];
