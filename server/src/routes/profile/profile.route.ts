import { Router, Request, Response, NextFunction } from "express";

import multer from "multer";

import profileController from "../../controllers/profile/profile.controller";
import { authMiddleware } from "../../middleware/auth.middleware";
import { uploadSingleImage } from "../../middleware/upload.middleware";

const router = Router();

router.use(authMiddleware);

const handlePhotoUpload = (req: Request, res: Response, next: NextFunction) => {
  uploadSingleImage(req, res, (error: unknown) => {
    if (error) {
      const tooLarge =
        error instanceof multer.MulterError && error.code === "LIMIT_FILE_SIZE";

      return res.status(tooLarge ? 413 : 400).json({
        success: false,
        message: tooLarge
          ? "Image must not exceed 5 MB"
          : "Invalid image upload",
      });
    }

    next();
  });
};

/**
 * @openapi
 * /api/profile:
 *   get:
 *     tags:
 *       - Profile
 *     summary: Get my profile
 *     security:
 *       - bearerAuth: []
 *     responses:
 *       200:
 *         description: Profile retrieved
 *       401:
 *         description: Unauthorized
 *
 *   patch:
 *     tags:
 *       - Profile
 *     summary: Update name and phone
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         application/json:
 *           schema:
 *             type: object
 *             properties:
 *               name:
 *                 type: string
 *                 example: Audrey Callysta
 *               phone:
 *                 type: string
 *                 nullable: true
 *                 example: "081234567890"
 *     responses:
 *       200:
 *         description: Profile updated
 *       400:
 *         description: Invalid profile data
 *       401:
 *         description: Unauthorized
 */
router.get("/", profileController.getProfile);

router.patch("/", profileController.updateProfile);

/**
 * @openapi
 * /api/profile/photo:
 *   patch:
 *     tags:
 *       - Profile
 *     summary: Upload or replace my profile photo
 *     security:
 *       - bearerAuth: []
 *     requestBody:
 *       required: true
 *       content:
 *         multipart/form-data:
 *           schema:
 *             type: object
 *             required:
 *               - photo
 *             properties:
 *               photo:
 *                 type: string
 *                 format: binary
 *     responses:
 *       200:
 *         description: Profile photo updated
 *       400:
 *         description: Invalid or missing image
 *       401:
 *         description: Unauthorized
 *       404:
 *         description: User not found
 *       413:
 *         description: Image exceeds 5 MB
 *       500:
 *         description: Upload failed
 */
router.patch("/photo", handlePhotoUpload, profileController.updateProfilePhoto);

export default router;
