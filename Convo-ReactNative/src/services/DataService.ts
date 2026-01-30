import { UserProfile, Post, Story, Chat, Message, LocalPost, Notification } from '../models';
import { COLORS } from '../constants/theme';
import { subMinutes, subHours, subDays } from 'date-fns';

// Mock Users
const currentUser: UserProfile = {
    id: 'u1',
    name: 'You',
    username: 'currentuser',
    email: 'user@example.com',
    profileImage: 'https://i.pravatar.cc/150?u=u1',
    bio: 'Living life one day at a time',
    followers: 1250,
    following: 450,
    posts: 42,
};

const users: UserProfile[] = [
    currentUser,
    {
        id: 'u2',
        name: 'Sarah Johnson',
        username: 'sarahj',
        email: 'sarah@example.com',
        profileImage: 'https://i.pravatar.cc/150?u=u2',
        bio: 'Photography enthusiast 📸',
    },
    {
        id: 'u3',
        name: 'Mike Chen',
        username: 'mikec',
        email: 'mike@example.com',
        profileImage: 'https://i.pravatar.cc/150?u=u3',
        bio: 'Tech & Coffee ☕️',
    },
    {
        id: 'u4',
        name: 'Emma Wilson',
        username: 'emmaw',
        email: 'emma@example.com',
        profileImage: 'https://i.pravatar.cc/150?u=u4',
        bio: 'Travel addict ✈️',
    },
    {
        id: 'u5',
        name: 'David Kim',
        username: 'davidk',
        email: 'david@example.com',
        profileImage: 'https://i.pravatar.cc/150?u=u5',
    },
];

// Mock Stories
const stories: Story[] = [
    {
        id: 's1',
        userId: 'u1',
        user: currentUser,
        imageURL: 'https://picsum.photos/id/101/400/800',
        isLive: false,
        hasNewStory: false,
        createdAt: subHours(new Date(), 2),
    },
    {
        id: 's2',
        userId: 'u2',
        user: users[1],
        imageURL: 'https://picsum.photos/id/102/400/800',
        isLive: true,
        hasNewStory: true,
        createdAt: subMinutes(new Date(), 30),
    },
    {
        id: 's3',
        userId: 'u3',
        user: users[2],
        imageURL: 'https://picsum.photos/id/103/400/800',
        isLive: false,
        hasNewStory: true,
        createdAt: subHours(new Date(), 5),
    },
    {
        id: 's4',
        userId: 'u4',
        user: users[3],
        imageURL: 'https://picsum.photos/id/104/400/800',
        isLive: false,
        hasNewStory: true,
        createdAt: subHours(new Date(), 12),
    },
];

// Mock Posts
const posts: Post[] = [
    {
        id: 'p1',
        userId: 'u2',
        user: users[1],
        content: 'Just captured this amazing sunset! 🌅 #nature #photography',
        imageURL: 'https://picsum.photos/id/10/800/600',
        likes: 124,
        comments: 12,
        shares: 5,
        timestamp: '2h ago',
        createdAt: subHours(new Date(), 2),
        isLiked: true,
    },
    {
        id: 'p2',
        userId: 'u3',
        user: users[2],
        content: 'Working on a new React Native project. It is going to be awesome! 💻 #coding #reactnative',
        likes: 85,
        comments: 24,
        shares: 2,
        timestamp: '5h ago',
        createdAt: subHours(new Date(), 5),
        isLiked: false,
    },
    {
        id: 'p3',
        userId: 'u4',
        user: users[3],
        content: 'Best coffee in town! You have to try their cappuccino. ☕️',
        imageURL: 'https://picsum.photos/id/1060/800/600',
        likes: 256,
        comments: 45,
        shares: 12,
        timestamp: '1d ago',
        createdAt: subDays(new Date(), 1),
        isLiked: false,
    },
];

// Mock Messages for Chat c1
const messages: Message[] = [
    {
        id: 'm1-1',
        text: 'Hi Sarah!',
        senderId: 'u1',
        chatId: 'c1',
        timestamp: subHours(new Date(), 1),
        isRead: true,
        type: 'text',
        status: 'read',
    },
    {
        id: 'm1-2',
        text: 'Hey! How are you?',
        senderId: 'u2',
        chatId: 'c1',
        timestamp: subMinutes(new Date(), 55),
        isRead: true,
        type: 'text',
        status: 'read',
    },
    {
        id: 'm1-3',
        text: 'I am doing great, thanks! Just working on some code.',
        senderId: 'u1',
        chatId: 'c1',
        timestamp: subMinutes(new Date(), 50),
        isRead: true,
        type: 'text',
        status: 'read',
    },
    {
        id: 'm1-4',
        text: 'That sounds fun! By the way...',
        senderId: 'u2',
        chatId: 'c1',
        timestamp: subMinutes(new Date(), 10),
        isRead: false,
        type: 'text',
        status: 'delivered',
    },
    {
        id: 'm1',
        text: 'Hey! Are we still on for lunch?',
        senderId: 'u2',
        chatId: 'c1',
        timestamp: subMinutes(new Date(), 5),
        isRead: false,
        type: 'text',
        status: 'delivered',
    },
];

// Mock Chats
const chats: Chat[] = [
    {
        id: 'c1',
        participants: [users[1]],
        lastMessage: {
            id: 'm1',
            text: 'Hey! Are we still on for lunch?',
            senderId: 'u2',
            chatId: 'c1',
            timestamp: subMinutes(new Date(), 5),
            isRead: false,
            type: 'text',
            status: 'delivered',
        },
        unreadCount: 2,
        isGroup: false,
        updatedAt: subMinutes(new Date(), 5),
        messages: messages, // Added messages for chat c1
    },
    {
        id: 'c2',
        participants: [users[2]],
        lastMessage: {
            id: 'm2',
            text: 'Check out this repo I found',
            senderId: 'u1',
            chatId: 'c2',
            timestamp: subHours(new Date(), 2),
            isRead: true,
            type: 'text',
            status: 'read',
        },
        unreadCount: 0,
        isGroup: false,
        updatedAt: subHours(new Date(), 2),
        messages: [],
    },
    {
        id: 'c3',
        participants: [users[3], users[4]],
        lastMessage: {
            id: 'm3',
            text: 'David: I will be there in 10',
            senderId: 'u5',
            chatId: 'c3',
            timestamp: subDays(new Date(), 1),
            isRead: true,
            type: 'text',
            status: 'read',
        },
        unreadCount: 0,
        isGroup: true,
        groupName: 'Weekend Trip',
        updatedAt: subDays(new Date(), 1),
        messages: [],
    },
];

// Mock Messages for Chat c1


// Mock Local Posts
const localPosts: LocalPost[] = [
    {
        id: 'lp1',
        content: 'Why is the traffic so bad on Main St today? 🚗',
        distance: '0.5km',
        color: COLORS.pastelRed,
        upvotes: 42,
        replies: 5,
        createdAt: subMinutes(new Date(), 15),
        isAnonymous: true,
    },
    {
        id: 'lp2',
        content: 'Anyone know a good place to study late at night?',
        distance: '1.2km',
        color: COLORS.pastelBlue,
        upvotes: 12,
        replies: 8,
        createdAt: subHours(new Date(), 1),
        isAnonymous: true,
    },
    {
        id: 'lp3',
        content: 'Found a lost dog near the park. Please share!',
        distance: '2.0km',
        color: COLORS.pastelGreen,
        upvotes: 156,
        replies: 24,
        createdAt: subHours(new Date(), 3),
        isAnonymous: true,
    },
    {
        id: 'lp4',
        content: 'Just saw a shooting star! 🌠',
        distance: '5.0km',
        color: COLORS.pastelPurple,
        upvotes: 89,
        replies: 2,
        createdAt: subHours(new Date(), 4),
        isAnonymous: true,
    },
];

class DataService {
    getCurrentUser() {
        return currentUser;
    }

    getStories() {
        return stories;
    }

    getPosts() {
        return posts;
    }

    getChats() {
        return chats;
    }

    getMessages(chatId: string) {
        if (chatId === 'c1') return messages;
        return [];
    }

    getLocalPosts() {
        return localPosts;
    }

    getNotificationCounts() {
        return {
            feed: 3,
            local: 5,
            chats: 2,
            profile: 1,
        };
    }
}

export default new DataService();
