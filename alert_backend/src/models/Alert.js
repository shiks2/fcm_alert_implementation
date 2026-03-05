import mongoose from 'mongoose';

const alertSchema = mongoose.Schema({
    alertType: {
        type: String,
        enum: ['CRITICAL', 'WARNING', 'INFO'],
        required: true,
    },
    message: {
        type: String,
        required: true,
    },
    userId: {
        type: mongoose.Schema.Types.ObjectId,
        required: true,
        ref: 'User',
    },
    timestamp: {
        type: Date,
        default: Date.now,
    },
}, {
    timestamps: true,
});

const Alert = mongoose.model('Alert', alertSchema);

export default Alert;
