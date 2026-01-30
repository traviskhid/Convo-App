import { Message } from '../models';

type Listener = (message: Message) => void;
type TypingListener = (isTyping: boolean) => void;

class ChatService {
    private listeners: Listener[] = [];
    private typingListeners: TypingListener[] = [];

    connect() {
        console.log('Connected to Chat Socket');
    }

    disconnect() {
        console.log('Disconnected from Chat Socket');
    }

    sendMessage(text: string, chatId: string): Message {
        const newMessage: Message = {
            id: Date.now().toString(),
            text,
            senderId: 'current-user',
            chatId,
            timestamp: new Date(),
            isRead: false,
            reactions: {},
            type: 'text',
            status: 'sent'
        };

        // Simulate network delay and auto-reply
        setTimeout(() => {
            this.simulateReply(chatId);
        }, 2000);

        return newMessage;
    }

    onMessage(callback: Listener) {
        this.listeners.push(callback);
        return () => {
            this.listeners = this.listeners.filter(l => l !== callback);
        };
    }

    onTyping(callback: TypingListener) {
        this.typingListeners.push(callback);
        return () => {
            this.typingListeners = this.typingListeners.filter(l => l !== callback);
        };
    }

    private simulateReply(chatId: string) {
        // 1. Simulate typing
        this.notifyTyping(true);

        setTimeout(() => {
            this.notifyTyping(false);

            const reply: Message = {
                id: Date.now().toString(),
                text: "That sounds interesting! Tell me more.",
                senderId: 'other-user', // In a real app, this would be the ID of the person you're chatting with
                chatId,
                timestamp: new Date(),
                isRead: false,
                reactions: {},
                type: 'text',
                status: 'delivered'
            };

            this.notifyListeners(reply);
        }, 1500);
    }

    private notifyListeners(message: Message) {
        this.listeners.forEach(listener => listener(message));
    }

    private notifyTyping(isTyping: boolean) {
        this.typingListeners.forEach(listener => listener(isTyping));
    }
}

export default new ChatService();
