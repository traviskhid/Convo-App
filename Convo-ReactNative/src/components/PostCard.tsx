import React from 'react';
import { View, Text, Image, StyleSheet, TouchableOpacity, Dimensions } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { Post } from '../models';
import { THEME } from '../constants/theme';

interface PostCardProps {
    post: Post;
    onLike: () => void;
    onComment: () => void;
    onShare: () => void;
}

const { width } = Dimensions.get('window');

export default function PostCard({ post, onLike, onComment, onShare }: PostCardProps) {
    return (
        <View style={styles.container}>
            {/* Header */}
            <View style={styles.header}>
                <View style={styles.userInfo}>
                    <Image source={{ uri: post.user.profileImage }} style={styles.avatar} />
                    <View style={styles.userText}>
                        <Text style={styles.name}>{post.user.name}</Text>
                        <Text style={styles.timestamp}>{post.timestamp}</Text>
                    </View>
                </View>
                <TouchableOpacity>
                    <Ionicons name="ellipsis-horizontal" size={20} color={THEME.colors.textSecondary} />
                </TouchableOpacity>
            </View>

            {/* Content */}
            <Text style={styles.content}>{post.content}</Text>

            {/* Image */}
            {post.imageURL && (
                <Image source={{ uri: post.imageURL }} style={styles.postImage} resizeMode="cover" />
            )}

            {/* Actions */}
            <View style={styles.actions}>
                <TouchableOpacity style={styles.actionButton} onPress={onLike}>
                    <Ionicons
                        name={post.isLiked ? "heart" : "heart-outline"}
                        size={24}
                        color={post.isLiked ? THEME.colors.danger : THEME.colors.text}
                    />
                    <Text style={styles.actionText}>{post.likes}</Text>
                </TouchableOpacity>

                <TouchableOpacity style={styles.actionButton} onPress={onComment}>
                    <Ionicons name="chatbubble-outline" size={22} color={THEME.colors.text} />
                    <Text style={styles.actionText}>{post.comments}</Text>
                </TouchableOpacity>

                <TouchableOpacity style={styles.actionButton} onPress={onShare}>
                    <Ionicons name="share-social-outline" size={22} color={THEME.colors.text} />
                    <Text style={styles.actionText}>{post.shares}</Text>
                </TouchableOpacity>
            </View>
        </View>
    );
}

const styles = StyleSheet.create({
    container: {
        backgroundColor: THEME.colors.background,
        marginBottom: THEME.spacing.s,
        paddingVertical: THEME.spacing.m,
        borderBottomWidth: 1,
        borderBottomColor: THEME.colors.surface,
    },
    header: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'center',
        paddingHorizontal: THEME.spacing.l,
        marginBottom: THEME.spacing.s,
    },
    userInfo: {
        flexDirection: 'row',
        alignItems: 'center',
    },
    avatar: {
        width: 40,
        height: 40,
        borderRadius: 20,
        marginRight: THEME.spacing.s,
    },
    userText: {
        justifyContent: 'center',
    },
    name: {
        fontWeight: '600',
        fontSize: THEME.fontSize.m,
        color: THEME.colors.text,
    },
    timestamp: {
        fontSize: THEME.fontSize.xs,
        color: THEME.colors.textSecondary,
    },
    content: {
        fontSize: THEME.fontSize.m,
        color: THEME.colors.text,
        paddingHorizontal: THEME.spacing.l,
        marginBottom: THEME.spacing.m,
        lineHeight: 22,
    },
    postImage: {
        width: width,
        height: 300,
        marginBottom: THEME.spacing.m,
    },
    actions: {
        flexDirection: 'row',
        paddingHorizontal: THEME.spacing.l,
        gap: THEME.spacing.xl,
    },
    actionButton: {
        flexDirection: 'row',
        alignItems: 'center',
        gap: 6,
    },
    actionText: {
        fontSize: THEME.fontSize.s,
        color: THEME.colors.textSecondary,
    },
});
