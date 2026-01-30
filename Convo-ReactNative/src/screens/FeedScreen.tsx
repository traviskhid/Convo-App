import React, { useState, useEffect } from 'react';
import { View, Text, StyleSheet, FlatList, RefreshControl } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import { THEME } from '../constants/theme';
import DataService from '../services/DataService';
import { SafeAreaView } from 'react-native-safe-area-context';
import { Post, Story } from '../models';
import StoryCircle from '../components/StoryCircle';
import PostCard from '../components/PostCard';

export default function FeedScreen() {
    const [posts, setPosts] = useState<Post[]>([]);
    const [stories, setStories] = useState<Story[]>([]);
    const [refreshing, setRefreshing] = useState(false);

    useEffect(() => {
        loadData();
    }, []);

    const loadData = () => {
        setPosts(DataService.getPosts());
        setStories(DataService.getStories());
    };

    const onRefresh = React.useCallback(() => {
        setRefreshing(true);
        // Simulate network request
        setTimeout(() => {
            loadData();
            setRefreshing(false);
        }, 1500);
    }, []);

    const handleLike = (postId: string) => {
        // In a real app, this would call an API
        console.log('Like post:', postId);
    };

    const handleComment = (postId: string) => {
        console.log('Comment on post:', postId);
    };

    const handleShare = (postId: string) => {
        console.log('Share post:', postId);
    };

    const navigation = useNavigation();

    const renderHeader = () => (
        <View style={styles.storiesContainer}>
            <FlatList
                data={[{ id: 'current-user' } as any, ...stories]}
                horizontal
                showsHorizontalScrollIndicator={false}
                contentContainerStyle={styles.storiesContent}
                keyExtractor={(item) => item.id}
                renderItem={({ item, index }) => (
                    <StoryCircle
                        story={index === 0 ? undefined : item}
                        isCurrentUser={index === 0}
                        onPress={() => {
                            if (index !== 0) {
                                (navigation as any).navigate('StoryViewer', { story: item });
                            } else {
                                // Navigate to Create Flow if current user story tapped (or just log for now)
                                console.log('Current user story tapped');
                            }
                        }}
                    />
                )}
            />
        </View>
    );

    return (
        <SafeAreaView style={styles.container}>
            <View style={styles.header}>
                <Text style={styles.headerTitle}>Convo</Text>
            </View>
            <FlatList
                data={posts}
                keyExtractor={(item) => item.id}
                renderItem={({ item }) => (
                    <PostCard
                        post={item}
                        onLike={() => handleLike(item.id)}
                        onComment={() => handleComment(item.id)}
                        onShare={() => handleShare(item.id)}
                    />
                )}
                ListHeaderComponent={renderHeader}
                refreshControl={
                    <RefreshControl refreshing={refreshing} onRefresh={onRefresh} />
                }
                contentContainerStyle={styles.listContent}
            />
        </SafeAreaView>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: THEME.colors.background,
    },
    header: {
        paddingHorizontal: THEME.spacing.l,
        paddingVertical: THEME.spacing.m,
        borderBottomWidth: 1,
        borderBottomColor: THEME.colors.surface,
    },
    headerTitle: {
        fontSize: THEME.fontSize.xxl,
        fontWeight: 'bold',
        color: THEME.colors.primary,
    },
    listContent: {
        paddingBottom: THEME.spacing.xxl,
    },
    storiesContainer: {
        paddingVertical: THEME.spacing.m,
        borderBottomWidth: 1,
        borderBottomColor: THEME.colors.surface,
        backgroundColor: THEME.colors.background,
    },
    storiesContent: {
        paddingHorizontal: THEME.spacing.l,
    },
});
