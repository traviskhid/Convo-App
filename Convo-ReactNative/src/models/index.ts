export interface UserProfile {
    id: string;
    name: string;
    username: string;
    email: string;
    profileImage?: string;
    bio?: string;
    followers?: number;
    following?: number;
    posts?: number;
}

export interface Post {
    id: string;
    userId: string;
    user: UserProfile;
    content: string;
    imageURL?: string;
    likes: number;
    comments: number;
    shares: number;
    timestamp: string;
    createdAt: Date;
    isLiked?: boolean;
}

export interface Story {
    id: string;
    userId: string;
    user: UserProfile;
    imageURL: string;
    text?: string;
    isLive: boolean;
    hasNewStory: boolean;
    viewedAt?: Date;
    createdAt: Date;
}

export interface Message {
    id: string;
    text: string;
    senderId: string;
    chatId: string;
    timestamp: Date;
    isRead: boolean;
    type: 'text' | 'voice' | 'image' | 'video' | 'file';
    status: 'sending' | 'sent' | 'delivered' | 'read' | 'failed';
    voiceMessageURL?: string;
    voiceDuration?: number;
    mediaURL?: string;
    reactions?: Record<string, string[]>;
}

export interface Chat {
    id: string;
    participants: UserProfile[];
    lastMessage?: Message;
    unreadCount: number;
    isGroup: boolean;
    groupName?: string;
    groupImage?: string;
    messages: Message[];
    updatedAt: Date;
}

export interface LocalPost {
    id: string;
    content: string;
    distance: string;
    color: string;
    upvotes: number;
    replies: number;
    createdAt: Date;
    isAnonymous: boolean;
}

export interface Notification {
    id: string;
    type: 'like' | 'comment' | 'follow' | 'mention' | 'system';
    title: string;
    message: string;
    imageURL?: string;
    isRead: boolean;
    createdAt: Date;
    data?: any;
}
