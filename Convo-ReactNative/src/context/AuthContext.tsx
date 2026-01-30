import React, { createContext, useState, useContext, ReactNode } from 'react';
import { UserProfile } from '../models';
import DataService from '../services/DataService';

interface AuthContextType {
    user: UserProfile | null;
    isLoading: boolean;
    login: (email: string, password: string) => Promise<void>;
    register: (name: string, email: string, password: string) => Promise<void>;
    logout: () => void;
}

const AuthContext = createContext<AuthContextType | undefined>(undefined);

export const AuthProvider = ({ children }: { children: ReactNode }) => {
    const [user, setUser] = useState<UserProfile | null>(null);
    const [isLoading, setIsLoading] = useState(false);

    const login = async (email: string, password: string) => {
        setIsLoading(true);
        // Simulate network delay
        setTimeout(() => {
            // For now, always log in as the mock current user if credentials 'look' valid
            // In a real app, strict validation would happen here
            if (email && password) {
                const currentUser = DataService.getCurrentUser();
                setUser(currentUser);
            }
            setIsLoading(false);
        }, 1500);
    };

    const register = async (name: string, email: string, password: string) => {
        setIsLoading(true);
        setTimeout(() => {
            if (email && password && name) {
                // Mock creating a new user (just using the existing mock one for now)
                const currentUser = DataService.getCurrentUser();
                // Potentially update the name to what was entered
                // currentUser.name = name; 
                setUser(currentUser);
            }
            setIsLoading(false);
        }, 1500);
    };

    const logout = () => {
        setUser(null);
    };

    return (
        <AuthContext.Provider value={{ user, isLoading, login, register, logout }}>
            {children}
        </AuthContext.Provider>
    );
};

export const useAuth = () => {
    const context = useContext(AuthContext);
    if (!context) {
        throw new Error('useAuth must be used within an AuthProvider');
    }
    return context;
};
