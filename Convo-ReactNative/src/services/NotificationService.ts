import { Notification } from '../models';

class NotificationService {
    private listeners: ((notification: Notification) => void)[] = [];

    showInAppNotification(title: string, message: string, type: Notification['type'] = 'system') {
        const notification: Notification = {
            id: Math.random().toString(36).substr(2, 9),
            type,
            title,
            message,
            isRead: false,
            createdAt: new Date(),
        };

        this.notifyListeners(notification);
    }

    addListener(listener: (notification: Notification) => void) {
        this.listeners.push(listener);
        return () => {
            this.listeners = this.listeners.filter(l => l !== listener);
        };
    }

    private notifyListeners(notification: Notification) {
        this.listeners.forEach(listener => listener(notification));
    }
}

export default new NotificationService();
