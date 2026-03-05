import UserRepository from '../repositories/UserRepository.js';

class UserService {
    async registerUser(userData) {
        const userExists = await UserRepository.findByEmail(userData.email);
        if (userExists) {
            throw new Error('User already exists');
        }
        return await UserRepository.create(userData);
    }

    async getUserById(id) {
        const user = await UserRepository.findById(id);
        if (!user) {
            throw new Error('User not found');
        }
        return user;
    }

    async updateUser(id, userData) {
        const user = await UserRepository.update(id, userData);
        if (!user) {
            throw new Error('User not found');
        }
        return user;
    }
}

export default new UserService();
