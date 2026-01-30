import React from 'react';
import { View, Text, StyleSheet, TouchableOpacity } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { LocalPost } from '../models';
import { THEME } from '../constants/theme';

interface LocalPostCardProps {
    post: LocalPost;
    onUpvote: () => void;
    onReply: () => void;
}

export default function LocalPostCard({ post, onUpvote, onReply }: LocalPostCardProps) {
    return (
        <View style={[styles.container, { backgroundColor: post.color }]}>
            <View style={styles.contentContainer}>
                <Text style={styles.content}>{post.content}</Text>

                <View style={styles.footer}>
                    <View style={styles.metaInfo}>
                        <Ionicons name="location-sharp" size={14} color="rgba(0,0,0,0.5)" />
                        <Text style={styles.metaText}>{post.distance}</Text>
                        <Text style={styles.dot}>•</Text>
                        <Text style={styles.metaText}>{post.isAnonymous ? 'Anonymous' : 'User'}</Text>
                    </View>

                    <View style={styles.actions}>
                        <TouchableOpacity style={styles.actionButton} onPress={onUpvote}>
                            <Ionicons name="chevron-up" size={24} color="rgba(0,0,0,0.6)" />
                            <Text style={styles.actionText}>{post.upvotes}</Text>
                        </TouchableOpacity>

                        <TouchableOpacity style={styles.actionButton} onPress={onReply}>
                            <Ionicons name="chatbubble" size={18} color="rgba(0,0,0,0.6)" />
                            <Text style={styles.actionText}>{post.replies}</Text>
                        </TouchableOpacity>
                    </View>
                </View>
            </View>
        </View>
    );
}

const styles = StyleSheet.create({
    container: {
        borderRadius: THEME.borderRadius.l,
        marginBottom: THEME.spacing.m,
        minHeight: 150,
        shadowColor: "#000",
        shadowOffset: {
            width: 0,
            height: 2,
        },
        shadowOpacity: 0.1,
        shadowRadius: 3.84,
        elevation: 5,
    },
    contentContainer: {
        padding: THEME.spacing.l,
        flex: 1,
        justifyContent: 'space-between',
    },
    content: {
        fontSize: THEME.fontSize.l,
        fontWeight: '600',
        color: '#000', // Always black on pastel colors
        marginBottom: THEME.spacing.l,
        lineHeight: 28,
    },
    footer: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'flex-end',
    },
    metaInfo: {
        flexDirection: 'row',
        alignItems: 'center',
    },
    metaText: {
        fontSize: THEME.fontSize.xs,
        color: 'rgba(0,0,0,0.5)',
        marginLeft: 4,
        fontWeight: '600',
    },
    dot: {
        marginHorizontal: 6,
        color: 'rgba(0,0,0,0.5)',
    },
    actions: {
        flexDirection: 'row',
        alignItems: 'center',
        gap: THEME.spacing.l,
    },
    actionButton: {
        flexDirection: 'row',
        alignItems: 'center',
        gap: 4,
    },
    actionText: {
        fontSize: THEME.fontSize.s,
        fontWeight: 'bold',
        color: 'rgba(0,0,0,0.6)',
    },
});
