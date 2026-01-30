import React, { useState } from 'react';
import {
    View,
    Text,
    StyleSheet,
    TouchableOpacity,
    Image,
    TextInput,
    ActivityIndicator,
    Alert,
    SafeAreaView
} from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import * as ImagePicker from 'expo-image-picker';
import { useNavigation } from '@react-navigation/native';
import { THEME } from '../constants/theme';

export default function StoryCreatorScreen() {
    const navigation = useNavigation();
    const [image, setImage] = useState<string | null>(null);
    const [caption, setCaption] = useState('');
    const [isPosting, setIsPosting] = useState(false);

    const pickImage = async () => {
        // Request permissions
        const permissionResult = await ImagePicker.requestMediaLibraryPermissionsAsync();

        if (permissionResult.granted === false) {
            Alert.alert("Permission Required", "You need to allow access to your photos to create a story.");
            return;
        }

        const result = await ImagePicker.launchImageLibraryAsync({
            mediaTypes: ImagePicker.MediaTypeOptions.Images,
            allowsEditing: true,
            aspect: [9, 16],
            quality: 0.8,
        });

        if (!result.canceled) {
            setImage(result.assets[0].uri);
        }
    };

    const takePhoto = async () => {
        const permissionResult = await ImagePicker.requestCameraPermissionsAsync();

        if (permissionResult.granted === false) {
            Alert.alert("Permission Required", "You need to allow access to your camera to create a story.");
            return;
        }

        const result = await ImagePicker.launchCameraAsync({
            allowsEditing: true,
            aspect: [9, 16],
            quality: 0.8,
        });

        if (!result.canceled) {
            setImage(result.assets[0].uri);
        }
    }

    const handlePost = async () => {
        if (!image) return;

        setIsPosting(true);

        // Simulate network request
        setTimeout(() => {
            setIsPosting(false);
            Alert.alert("Success", "Your story has been posted!", [
                { text: "OK", onPress: () => navigation.goBack() }
            ]);
        }, 1500);
    };

    if (image) {
        return (
            <SafeAreaView style={styles.container}>
                <View style={styles.previewContainer}>
                    <Image source={{ uri: image }} style={styles.previewImage} />

                    <View style={styles.overlay}>
                        <View style={styles.topBar}>
                            <TouchableOpacity onPress={() => setImage(null)} style={styles.closeButton}>
                                <Ionicons name="close" size={28} color="#FFF" />
                            </TouchableOpacity>
                        </View>

                        <View style={styles.bottomBar}>
                            <TextInput
                                style={styles.captionInput}
                                placeholder="Add a caption..."
                                placeholderTextColor="#DDD"
                                value={caption}
                                onChangeText={setCaption}
                                multiline
                            />

                            <TouchableOpacity
                                style={[styles.postButton, isPosting && styles.disabledButton]}
                                onPress={handlePost}
                                disabled={isPosting}
                            >
                                {isPosting ? (
                                    <ActivityIndicator color="#FFF" />
                                ) : (
                                    <Text style={styles.postButtonText}>Share</Text>
                                )}
                            </TouchableOpacity>
                        </View>
                    </View>
                </View>
            </SafeAreaView>
        );
    }

    return (
        <SafeAreaView style={styles.container}>
            <View style={styles.header}>
                <TouchableOpacity onPress={() => navigation.goBack()}>
                    <Text style={styles.cancelText}>Cancel</Text>
                </TouchableOpacity>
                <Text style={styles.headerTitle}>New Story</Text>
                <View style={{ width: 60 }} />
            </View>

            <View style={styles.selectionContainer}>
                <View style={styles.iconPlaceholder}>
                    <Ionicons name="camera" size={60} color={THEME.colors.textSecondary} />
                </View>

                <Text style={styles.instructionText}>Create a Story</Text>

                <TouchableOpacity style={styles.actionButton} onPress={pickImage}>
                    <Ionicons name="images" size={24} color="#FFF" style={{ marginRight: 10 }} />
                    <Text style={styles.actionButtonText}>Select from Gallery</Text>
                </TouchableOpacity>

                <TouchableOpacity style={[styles.actionButton, styles.cameraButton]} onPress={takePhoto}>
                    <Ionicons name="camera-outline" size={24} color={THEME.colors.text} style={{ marginRight: 10 }} />
                    <Text style={[styles.actionButtonText, styles.cameraButtonText]}>Take Photo</Text>
                </TouchableOpacity>
            </View>
        </SafeAreaView>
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
        padding: THEME.spacing.m,
        borderBottomWidth: 1,
        borderBottomColor: THEME.colors.border,
    },
    cancelText: {
        fontSize: THEME.fontSize.m,
        color: THEME.colors.primary,
    },
    headerTitle: {
        fontSize: THEME.fontSize.l,
        fontWeight: 'bold',
        color: THEME.colors.text,
    },
    selectionContainer: {
        flex: 1,
        justifyContent: 'center',
        alignItems: 'center',
        padding: THEME.spacing.xl,
    },
    iconPlaceholder: {
        marginBottom: THEME.spacing.l,
    },
    instructionText: {
        fontSize: THEME.fontSize.xl,
        fontWeight: 'bold',
        color: THEME.colors.text,
        marginBottom: THEME.spacing.xl,
    },
    actionButton: {
        flexDirection: 'row',
        backgroundColor: THEME.colors.primary,
        paddingVertical: THEME.spacing.m,
        paddingHorizontal: THEME.spacing.xl,
        borderRadius: THEME.borderRadius.l,
        alignItems: 'center',
        width: '100%',
        justifyContent: 'center',
        marginBottom: THEME.spacing.m,
    },
    actionButtonText: {
        color: '#FFF',
        fontSize: THEME.fontSize.m,
        fontWeight: '600',
    },
    cameraButton: {
        backgroundColor: THEME.colors.surface,
        borderWidth: 1,
        borderColor: THEME.colors.border,
    },
    cameraButtonText: {
        color: THEME.colors.text,
    },
    // Preview Styles
    previewContainer: {
        flex: 1,
        backgroundColor: '#000',
    },
    previewImage: {
        width: '100%',
        height: '100%',
        resizeMode: 'cover',
    },
    overlay: {
        ...StyleSheet.absoluteFillObject,
        justifyContent: 'space-between',
        padding: THEME.spacing.m,
    },
    topBar: {
        flexDirection: 'row',
        justifyContent: 'flex-end',
        paddingTop: THEME.spacing.l,
    },
    closeButton: {
        padding: THEME.spacing.s,
        backgroundColor: 'rgba(0,0,0,0.5)',
        borderRadius: 20,
    },
    bottomBar: {
        backgroundColor: 'rgba(0,0,0,0.6)',
        padding: THEME.spacing.m,
        borderRadius: THEME.borderRadius.l,
    },
    captionInput: {
        color: '#FFF',
        fontSize: THEME.fontSize.m,
        marginBottom: THEME.spacing.m,
        maxHeight: 100,
    },
    postButton: {
        backgroundColor: THEME.colors.primary,
        padding: THEME.spacing.m,
        borderRadius: THEME.borderRadius.m,
        alignItems: 'center',
    },
    disabledButton: {
        opacity: 0.7,
    },
    postButtonText: {
        color: '#FFF',
        fontWeight: 'bold',
        fontSize: THEME.fontSize.m,
    }
});
