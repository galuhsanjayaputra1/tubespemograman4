// Test script untuk registrasi dan login
const axios = require('axios');

const BASE_URL = 'http://localhost:3000/api';

async function testRegistrationAndLogin() {
    console.log('=== TESTING REGISTRATION AND LOGIN ===\n');

    const testUser = {
        username: 'testuser' + Date.now(),
        password: 'test123456',
        name: 'Test User',
        npm: '123456789',
        category: 'Mahasiswa'
    };

    try {
        // 1. Register
        console.log('1. Registering user:', testUser.username);
        const registerResponse = await axios.post(`${BASE_URL}/auth/register`, testUser);
        console.log('✅ Registration successful:');
        console.log('   Response:', registerResponse.data);
        console.log('');

        // 2. Login
        console.log('2. Logging in with:', testUser.username);
        const loginResponse = await axios.post(`${BASE_URL}/auth/login`, {
            username: testUser.username,
            password: testUser.password
        });
        console.log('✅ Login successful:');
        console.log('   Token received:', loginResponse.data.data.token ? 'Yes' : 'No');
        console.log('   User:', loginResponse.data.data.user);
        console.log('');

        console.log('=== ALL TESTS PASSED ===');
    } catch (error) {
        console.error('❌ Error occurred:');
        if (error.response) {
            console.error('Status:', error.response.status);
            console.error('Message:', error.response.data.message);
            console.error('Full response:', JSON.stringify(error.response.data, null, 2));
        } else {
            console.error('Error:', error.message);
        }
    }
}

testRegistrationAndLogin();
