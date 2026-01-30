import { Post, UserProfile, Message, Chat } from '../models';
import DataService from './DataService';

export type SearchResultType = 'post' | 'user' | 'hashtag' | 'message';

export interface SearchResult {
    id: string;
    type: SearchResultType;
    title: string;
    subtitle: string;
    imageURL?: string;
    content?: string;
    data: any;
}

class SearchService {
    private recentSearches: string[] = [];

    getRecentSearches() {
        return this.recentSearches;
    }

    addRecentSearch(query: string) {
        if (!this.recentSearches.includes(query)) {
            this.recentSearches.unshift(query);
            if (this.recentSearches.length > 10) {
                this.recentSearches.pop();
            }
        }
    }

    clearRecentSearches() {
        this.recentSearches = [];
    }

    removeRecentSearch(query: string) {
        this.recentSearches = this.recentSearches.filter(s => s !== query);
    }

    async search(query: string, type: 'all' | SearchResultType = 'all'): Promise<SearchResult[]> {
        if (!query) return [];

        const results: SearchResult[] = [];
        const lowerQuery = query.toLowerCase();

        // Search Users
        if (type === 'all' || type === 'user') {
            // In a real app, this would be an API call
            // For now we just filter the mock users from DataService (which we can't access directly if not exposed)
            // So we'll mock some results
            const users = [DataService.getCurrentUser(), ...DataService.getChats().flatMap(c => c.participants)];
            const uniqueUsers = Array.from(new Set(users.map(u => u.id))).map(id => users.find(u => u.id === id)!);

            uniqueUsers.forEach(user => {
                if (user.name.toLowerCase().includes(lowerQuery) || user.username.toLowerCase().includes(lowerQuery)) {
                    results.push({
                        id: user.id,
                        type: 'user',
                        title: user.name,
                        subtitle: `@${user.username}`,
                        imageURL: user.profileImage,
                        data: user,
                    });
                }
            });
        }

        // Search Posts
        if (type === 'all' || type === 'post') {
            const posts = DataService.getPosts();
            posts.forEach(post => {
                if (post.content.toLowerCase().includes(lowerQuery)) {
                    results.push({
                        id: post.id,
                        type: 'post',
                        title: post.user.name,
                        subtitle: post.timestamp,
                        imageURL: post.user.profileImage,
                        content: post.content,
                        data: post,
                    });
                }
            });
        }

        // Search Messages
        if (type === 'all' || type === 'message') {
            const chats = DataService.getChats();
            chats.forEach(chat => {
                const messages = DataService.getMessages(chat.id);
                messages.forEach(message => {
                    if (message.text.toLowerCase().includes(lowerQuery)) {
                        results.push({
                            id: message.id,
                            type: 'message',
                            title: chat.participants[0].name, // Simplified
                            subtitle: message.timestamp.toLocaleTimeString(),
                            content: message.text,
                            data: { message, chat },
                        });
                    }
                });
            });
        }

        // Search Hashtags
        if (type === 'all' || type === 'hashtag') {
            if (query.startsWith('#') || 'photography'.includes(lowerQuery)) {
                results.push({
                    id: 'h1',
                    type: 'hashtag',
                    title: '#photography',
                    subtitle: '2.5K posts',
                    data: { tag: 'photography' },
                });
            }
        }

        return results;
    }
}

export default new SearchService();
