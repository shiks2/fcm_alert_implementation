import User from '../models/User.js';

class UserRepository {
    async create(userData) {
        const user = new User(userData);
        return await user.save();
    }

    async findById(id) {
        return await User.findById(id);
    }

    async findByEmail(email) {
        return await User.findOne({ email });
    }

    async update(id, data) {
        return await User.findByIdAndUpdate(id, data, { new: true });
    }
}

export default new UserRepository();
