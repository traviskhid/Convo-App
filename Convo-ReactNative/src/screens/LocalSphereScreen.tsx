import React, { useState, useEffect } from 'react';
import { View, Text, StyleSheet, FlatList, TouchableOpacity } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { SafeAreaView } from 'react-native-safe-area-context';
import { THEME } from '../constants/theme';
import DataService from '../services/DataService';
import { LocalPost } from '../models';
import LocalPostCard from '../components/LocalPostCard';

import * as Location from 'expo-location';

export default function LocalSphereScreen() {
    const [posts, setPosts] = useState<LocalPost[]>([]);
    const [locationName, setLocationName] = useState('Locating...');
    const [errorMsg, setErrorMsg] = useState<string | null>(null);

    useEffect(() => {
        setPosts(DataService.getLocalPosts());
        getLocation();
    }, []);

    const getLocation = async () => {
        let { status } = await Location.requestForegroundPermissionsAsync();
        if (status !== 'granted') {
            setErrorMsg('Permission to access location was denied');
            setLocationName('Location Denied');
            return;
        }

        let location = await Location.getCurrentPositionAsync({});
        if (location) {
            let address = await Location.reverseGeocodeAsync({
                latitude: location.coords.latitude,
                longitude: location.coords.longitude
            });

            if (address && address.length > 0) {
                const city = address[0].city || address[0].region;
                const country = address[0].country;
                if (city && country) {
                    setLocationName(`${city}, ${country}`);
                } else {
                    setLocationName(city || country || 'Unknown Location');
                }
            }
        }
    };

    const handleUpvote = (postId: string) => {
        console.log('Upvote:', postId);
    };

    const handleReply = (postId: string) => {
        console.log('Reply:', postId);
    };

    return (
        <SafeAreaView style={styles.container}>
            <View style={styles.header}>
                <Text style={styles.headerTitle}>Local Sphere</Text>
                <View style={styles.locationBadge}>
                    <Ionicons name="location" size={14} color={THEME.colors.primary} />
                    <Text style={styles.locationText}>{locationName}</Text>
                </View>
            </View>

            <FlatList
                data={posts}
                keyExtractor={(item) => item.id}
                renderItem={({ item }) => (
                    <LocalPostCard
                        post={item}
                        onUpvote={() => handleUpvote(item.id)}
                        onReply={() => handleReply(item.id)}
                    />
                )}
                contentContainerStyle={styles.listContent}
            />

            <TouchableOpacity style={styles.fab}>
                <Ionicons name="add" size={30} color="#FFF" />
            </TouchableOpacity>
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
        flexDirection: 'row',
        justifyContent: 'space-between',
        alignItems: 'center',
    },
    headerTitle: {
        fontSize: THEME.fontSize.xxl,
        fontWeight: 'bold',
        color: THEME.colors.primary,
    },
    locationBadge: {
        flexDirection: 'row',
        alignItems: 'center',
        backgroundColor: THEME.colors.surface,
        paddingHorizontal: THEME.spacing.m,
        paddingVertical: THEME.spacing.s,
        borderRadius: THEME.borderRadius.l,
        gap: 4,
    },
    locationText: {
        fontSize: THEME.fontSize.s,
        color: THEME.colors.primary,
        fontWeight: '600',
    },
    listContent: {
        padding: THEME.spacing.l,
        paddingBottom: 80, // Space for FAB
    },
    fab: {
        position: 'absolute',
        bottom: 20,
        right: 20,
        width: 56,
        height: 56,
        borderRadius: 28,
        backgroundColor: THEME.colors.primary,
        justifyContent: 'center',
        alignItems: 'center',
        shadowColor: "#000",
        shadowOffset: {
            width: 0,
            height: 4,
        },
        shadowOpacity: 0.3,
        shadowRadius: 4.65,
        elevation: 8,
    },
});
