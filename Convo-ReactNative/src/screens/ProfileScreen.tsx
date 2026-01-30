import React from 'react';
import { View, Text, StyleSheet, Image, TouchableOpacity, ScrollView } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { SafeAreaView } from 'react-native-safe-area-context';
import { THEME } from '../constants/theme';
import DataService from '../services/DataService';

export default function ProfileScreen() {
    const user = DataService.getCurrentUser();

    return (
        <SafeAreaView style={styles.container}>
            <View style={styles.header}>
                <Text style={styles.headerTitle}>{user.username}</Text>
                <TouchableOpacity>
                    <Ionicons name="menu" size={24} color={THEME.colors.text} />
                </TouchableOpacity>
            </View>

            <ScrollView contentContainerStyle={styles.scrollContent}>
                {/* Profile Info */}
                <View style={styles.profileHeader}>
                    <Image source={{ uri: user.profileImage }} style={styles.avatar} />

                    <View style={styles.statsContainer}>
                        <View style={styles.statItem}>
                            <Text style={styles.statNumber}>{user.posts}</Text>
                            <Text style={styles.statLabel}>Posts</Text>
                        </View>
                        <View style={styles.statItem}>
                            <Text style={styles.statNumber}>{user.followers}</Text>
                            <Text style={styles.statLabel}>Followers</Text>
                        </View>
                        <View style={styles.statItem}>
                            <Text style={styles.statNumber}>{user.following}</Text>
                            <Text style={styles.statLabel}>Following</Text>
                        </View>
                    </View>
                </View>

                <View style={styles.bioContainer}>
                    <Text style={styles.name}>{user.name}</Text>
                    <Text style={styles.bio}>{user.bio}</Text>
                </View>

                {/* Action Buttons */}
                <View style={styles.actionsContainer}>
                    <TouchableOpacity style={styles.primaryButton}>
                        <Text style={styles.primaryButtonText}>Edit Profile</Text>
                    </TouchableOpacity>
                    <TouchableOpacity style={styles.secondaryButton}>
                        <Text style={styles.secondaryButtonText}>Share Profile</Text>
                    </TouchableOpacity>
                </View>

                {/* Content Tabs Placeholder */}
                <View style={styles.contentTabs}>
                    <TouchableOpacity style={styles.activeTab}>
                        <Ionicons name="grid" size={24} color={THEME.colors.text} />
                    </TouchableOpacity>
                    <TouchableOpacity style={styles.tab}>
                        <Ionicons name="pricetag-outline" size={24} color={THEME.colors.textSecondary} />
                    </TouchableOpacity>
                </View>

                {/* Grid Placeholder */}
                <View style={styles.gridContainer}>
                    {[1, 2, 3, 4, 5, 6].map((item) => (
                        <View key={item} style={styles.gridItem}>
                            <Image
                                source={{ uri: `https://picsum.photos/id/${10 + item}/200` }}
                                style={styles.gridImage}
                            />
                        </View >
                    ))}
                </View >
            </ScrollView >
        </SafeAreaView >
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: THEME.colors.background,
    },
    header: {
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'center',
        paddingHorizontal: THEME.spacing.l,
        paddingVertical: THEME.spacing.m,
    },
    headerTitle: {
        fontSize: THEME.fontSize.l,
        fontWeight: 'bold',
        color: THEME.colors.text,
    },
    scrollContent: {
        paddingBottom: THEME.spacing.xxl,
    },
    profileHeader: {
        flexDirection: 'row',
        alignItems: 'center',
        paddingHorizontal: THEME.spacing.l,
        marginBottom: THEME.spacing.m,
    },
    avatar: {
        width: 80,
        height: 80,
        borderRadius: 40,
        marginRight: THEME.spacing.xl,
    },
    statsContainer: {
        flex: 1,
        flexDirection: 'row',
        justifyContent: 'space-around',
    },
    statItem: {
        alignItems: 'center',
    },
    statNumber: {
        fontSize: THEME.fontSize.l,
        fontWeight: 'bold',
        color: THEME.colors.text,
    },
    statLabel: {
        fontSize: THEME.fontSize.xs,
        color: THEME.colors.textSecondary,
    },
    bioContainer: {
        paddingHorizontal: THEME.spacing.l,
        marginBottom: THEME.spacing.l,
    },
    name: {
        fontSize: THEME.fontSize.m,
        fontWeight: 'bold',
        color: THEME.colors.text,
        marginBottom: 4,
    },
    bio: {
        fontSize: THEME.fontSize.m,
        color: THEME.colors.text,
    },
    actionsContainer: {
        flexDirection: 'row',
        paddingHorizontal: THEME.spacing.l,
        gap: THEME.spacing.s,
        marginBottom: THEME.spacing.xl,
    },
    primaryButton: {
        flex: 1,
        backgroundColor: THEME.colors.surface,
        paddingVertical: THEME.spacing.s,
        borderRadius: THEME.borderRadius.m,
        alignItems: 'center',
    },
    primaryButtonText: {
        fontWeight: '600',
        color: THEME.colors.text,
    },
    secondaryButton: {
        flex: 1,
        backgroundColor: THEME.colors.surface,
        paddingVertical: THEME.spacing.s,
        borderRadius: THEME.borderRadius.m,
        alignItems: 'center',
    },
    secondaryButtonText: {
        fontWeight: '600',
        color: THEME.colors.text,
    },
    contentTabs: {
        flexDirection: 'row',
        borderTopWidth: 1,
        borderTopColor: THEME.colors.surface,
        marginBottom: 1,
    },
    tab: {
        flex: 1,
        alignItems: 'center',
        paddingVertical: THEME.spacing.m,
    },
    activeTab: {
        flex: 1,
        alignItems: 'center',
        paddingVertical: THEME.spacing.m,
        borderBottomWidth: 1,
        borderBottomColor: THEME.colors.text,
    },
    gridContainer: {
        flexDirection: 'row',
        flexWrap: 'wrap',
    },
    gridItem: {
        width: '33.33%',
        aspectRatio: 1,
        padding: 1,
    },
    gridImage: {
        width: '100%',
        height: '100%',
    },
});
