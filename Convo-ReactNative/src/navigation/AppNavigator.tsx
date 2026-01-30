import React from 'react';
import { createBottomTabNavigator } from '@react-navigation/bottom-tabs';
import { createStackNavigator } from '@react-navigation/stack';
import { NavigationContainer } from '@react-navigation/native'; // Keep NavigationContainer
import { Ionicons } from '@expo/vector-icons';
import { THEME } from '../constants/theme';

// Screens
import FeedScreen from '../screens/FeedScreen';
import SearchScreen from '../screens/SearchScreen';
import LocalSphereScreen from '../screens/LocalSphereScreen';
import CreateScreen from '../screens/CreateScreen';
import ChatListScreen from '../screens/ChatListScreen';
import ChatDetailScreen from '../screens/ChatDetailScreen';
import StoryViewerScreen from '../screens/StoryViewerScreen';
import StoryCreatorScreen from '../screens/StoryCreatorScreen';
import PostCreatorScreen from '../screens/PostCreatorScreen';
import LiveStreamScreen from '../screens/LiveStreamScreen';
import ProfileScreen from '../screens/ProfileScreen';
import LoginScreen from '../screens/auth/LoginScreen';
import SignUpScreen from '../screens/auth/SignUpScreen';
import ForgotPasswordScreen from '../screens/auth/ForgotPasswordScreen';
import { useAuth } from '../context/AuthContext';
import { ActivityIndicator, View } from 'react-native';

const Tab = createBottomTabNavigator();

const ChatStack = createStackNavigator();
const CreateStack = createStackNavigator();
const AuthStack = createStackNavigator();

function ChatStackNavigator() {
    return (
        <ChatStack.Navigator screenOptions={{ headerShown: false }}>
            <ChatStack.Screen name="ChatList" component={ChatListScreen} />
            <ChatStack.Screen name="ChatDetail" component={ChatDetailScreen} />
        </ChatStack.Navigator>
    );
}

function CreateStackNavigator() {
    return (
        <CreateStack.Navigator screenOptions={{ headerShown: false, presentation: 'modal' }}>
            <CreateStack.Screen name="CreateMenu" component={CreateScreen} />
            <CreateStack.Screen name="StoryCreator" component={StoryCreatorScreen} />
            <CreateStack.Screen name="PostCreator" component={PostCreatorScreen} />
            <CreateStack.Screen name="LiveStream" component={LiveStreamScreen} />
        </CreateStack.Navigator>
    );
}

function AuthNavigator() {
    return (
        <AuthStack.Navigator screenOptions={{ headerShown: false }}>
            <AuthStack.Screen name="Login" component={LoginScreen} />
            <AuthStack.Screen name="SignUp" component={SignUpScreen} />
            <AuthStack.Screen name="ForgotPassword" component={ForgotPasswordScreen} />
        </AuthStack.Navigator>
    );
}

function AuthenticatedNavigator() {
    return (
        <CreateStack.Navigator screenOptions={{ headerShown: false, presentation: 'card' }}>
            <CreateStack.Screen name="Main" component={MainTabNavigator} />
            <CreateStack.Screen
                name="StoryViewer"
                component={StoryViewerScreen}
                options={{
                    presentation: 'modal',
                    gestureEnabled: true,
                }}
            />
            <CreateStack.Screen
                name="CreateFlow"
                component={CreateStackNavigator}
                options={{ presentation: 'modal', headerShown: false }}
            />
        </CreateStack.Navigator>
    );
}

export default function AppNavigator() {
    const { user, isLoading } = useAuth();

    if (isLoading) {
        return (
            <View style={{ flex: 1, justifyContent: 'center', alignItems: 'center', backgroundColor: THEME.colors.background }}>
                <ActivityIndicator color={THEME.colors.primary} />
            </View>
        );
    }

    return (
        <NavigationContainer>
            {user ? <AuthenticatedNavigator /> : <AuthNavigator />}
        </NavigationContainer >
    );
}

function MainTabNavigator() {
    return (
        <Tab.Navigator
            screenOptions={({ route }) => ({
                tabBarIcon: ({ focused, color, size }) => {
                    let iconName: any; // Changed type to any as per instruction

                    if (route.name === 'Feed') {
                        iconName = focused ? 'home' : 'home-outline';
                    } else if (route.name === 'Search') {
                        iconName = focused ? 'search' : 'search-outline';
                    } else if (route.name === 'Local') {
                        iconName = focused ? 'location' : 'location-outline';
                    } else if (route.name === 'Create') {
                        iconName = focused ? 'add-circle' : 'add-circle-outline';
                    } else if (route.name === 'Chats') {
                        iconName = focused ? 'chatbubbles' : 'chatbubbles-outline';
                    } else if (route.name === 'Profile') {
                        iconName = focused ? 'person' : 'person-outline';
                    }
                    // Removed the 'else { iconName = 'help-circle'; }' block as per instruction

                    // Removed special styling for Create tab as per instruction
                    return <Ionicons name={iconName} size={size} color={color} />;
                },
                tabBarActiveTintColor: THEME.colors.primary,
                tabBarInactiveTintColor: 'gray',
                headerShown: false,
            })}
        >
            <Tab.Screen name="Feed" component={FeedScreen} />
            <Tab.Screen name="Search" component={SearchScreen} />
            <Tab.Screen name="Local" component={LocalSphereScreen} />
            <Tab.Screen
                name="Create"
                component={CreateStackNavigator}
                listeners={({ navigation }) => ({
                    tabPress: (e) => {
                        e.preventDefault();
                        navigation.navigate('CreateFlow');
                    },
                })}
            />
            <Tab.Screen name="Chats" component={ChatStackNavigator} />
            <Tab.Screen name="Profile" component={ProfileScreen} />
        </Tab.Navigator>
    );
}
