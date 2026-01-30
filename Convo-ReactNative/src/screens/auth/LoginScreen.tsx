import React, { useState } from 'react';
import { View, Text, StyleSheet, TextInput, TouchableOpacity, ActivityIndicator, Alert, KeyboardAvoidingView, Platform } from 'react-native';
import { useNavigation } from '@react-navigation/native';
import { SafeAreaView } from 'react-native-safe-area-context';
import { THEME } from '../../constants/theme';
import { useAuth } from '../../context/AuthContext';
import { Ionicons } from '@expo/vector-icons';

export default function LoginScreen() {
    const navigation = useNavigation();
    const { login, isLoading } = useAuth();

    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');

    const handleLogin = async () => {
        if (!email || !password) {
            Alert.alert('Error', 'Please fill in all fields');
            return;
        }
        await login(email, password);
    };

    return (
        <SafeAreaView style={styles.container}>
            <KeyboardAvoidingView
                behavior={Platform.OS === 'ios' ? 'padding' : 'height'}
                style={styles.content}
            >
                <View style={styles.header}>
                    <Text style={styles.title}>Welcome Back</Text>
                    <Text style={styles.subtitle}>Sign in to continue</Text>
                </View>

                <View style={styles.form}>
                    <View style={styles.inputContainer}>
                        <Ionicons name="mail-outline" size={20} color={THEME.colors.textSecondary} style={styles.icon} />
                        <TextInput
                            style={styles.input}
                            placeholder="Email"
                            value={email}
                            onChangeText={setEmail}
                            autoCapitalize="none"
                            keyboardType="email-address"
                        />
                    </View>

                    <View style={styles.inputContainer}>
                        <Ionicons name="lock-closed-outline" size={20} color={THEME.colors.textSecondary} style={styles.icon} />
                        <TextInput
                            style={styles.input}
                            placeholder="Password"
                            value={password}
                            onChangeText={setPassword}
                            secureTextEntry
                        />
                    </View>

                    <TouchableOpacity style={styles.forgotButton} onPress={() => navigation.navigate('ForgotPassword' as never)}>
                        <Text style={styles.forgotText}>Forgot Password?</Text>
                    </TouchableOpacity>

                    <TouchableOpacity
                        style={[styles.button, isLoading && styles.buttonDisabled]}
                        onPress={handleLogin}
                        disabled={isLoading}
                    >
                        {isLoading ? (
                            <ActivityIndicator color="#FFF" />
                        ) : (
                            <Text style={styles.buttonText}>Sign In</Text>
                        )}
                    </TouchableOpacity>

                    <View style={styles.footer}>
                        <Text style={styles.footerText}>Don't have an account? </Text>
                        <TouchableOpacity onPress={() => navigation.navigate('SignUp' as never)}>
                            <Text style={styles.linkText}>Sign Up</Text>
                        </TouchableOpacity>
                    </View>
                </View>
            </KeyboardAvoidingView>
        </SafeAreaView>
    );
}

const styles = StyleSheet.create({
    container: {
        flex: 1,
        backgroundColor: THEME.colors.background,
    },
    content: {
        flex: 1,
        padding: THEME.spacing.xl,
        justifyContent: 'center',
    },
    header: {
        marginBottom: THEME.spacing.xxl,
    },
    title: {
        fontSize: 32,
        fontWeight: 'bold',
        color: THEME.colors.primary,
        marginBottom: THEME.spacing.s,
    },
    subtitle: {
        fontSize: THEME.fontSize.m,
        color: THEME.colors.textSecondary,
    },
    form: {
        gap: THEME.spacing.l,
    },
    inputContainer: {
        flexDirection: 'row',
        alignItems: 'center',
        backgroundColor: THEME.colors.surface,
        borderRadius: THEME.borderRadius.m,
        paddingHorizontal: THEME.spacing.m,
        height: 50,
        borderWidth: 1,
        borderColor: THEME.colors.border,
    },
    icon: {
        marginRight: THEME.spacing.s,
    },
    input: {
        flex: 1,
        fontSize: THEME.fontSize.m,
        color: THEME.colors.text,
    },
    forgotButton: {
        alignSelf: 'flex-end',
    },
    forgotText: {
        color: THEME.colors.primary,
        fontSize: THEME.fontSize.s,
        fontWeight: '600',
    },
    button: {
        backgroundColor: THEME.colors.primary,
        height: 50,
        borderRadius: THEME.borderRadius.m,
        justifyContent: 'center',
        alignItems: 'center',
        marginTop: THEME.spacing.m,
    },
    buttonDisabled: {
        opacity: 0.7,
    },
    buttonText: {
        color: '#FFF',
        fontSize: THEME.fontSize.m,
        fontWeight: 'bold',
    },
    footer: {
        flexDirection: 'row',
        justifyContent: 'center',
        marginTop: THEME.spacing.xl,
    },
    footerText: {
        color: THEME.colors.textSecondary,
        fontSize: THEME.fontSize.m,
    },
    linkText: {
        color: THEME.colors.primary,
        fontWeight: 'bold',
        fontSize: THEME.fontSize.m,
    },
});
