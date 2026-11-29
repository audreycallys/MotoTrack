import { Request, Response } from "express";
import { eq } from "drizzle-orm";

import { db } from "../../config/db";
import { usersTable, rolesTable } from "../../config/schema";

import { updateProfileSchema } from "../../validations/profile/profile.validation";

import {
  uploadToCloudinary,
  deleteFromCloudinary,
} from "../../services/cloudinary.service";

class ProfileController {
  // GET MY PROFILE
  getProfile = async (req: Request, res: Response) => {
    try {
      if (!req.user) {
        return res.status(401).json({
          success: false,
          message: "Authentication required",
        });
      }

      const [profile] = await db
        .select({
          id: usersTable.id,
          name: usersTable.name,
          email: usersTable.email,
          phone: usersTable.phone,
          profileImageUrl: usersTable.profileImageUrl,
          role: rolesTable.title,
          createdAt: usersTable.createdAt,
          updatedAt: usersTable.updatedAt,
        })
        .from(usersTable)
        .innerJoin(rolesTable, eq(usersTable.roleId, rolesTable.id))
        .where(eq(usersTable.id, req.user.id))
        .limit(1);

      if (!profile) {
        return res.status(404).json({
          success: false,
          message: "User not found",
        });
      }

      return res.status(200).json({
        success: true,
        message: "Profile retrieved successfully",
        data: profile,
      });
    } catch (error) {
      console.error("Get profile error:", error);

      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  // UPDATE MY NAME AND PHONE
  updateProfile = async (req: Request, res: Response) => {
    try {
      if (!req.user) {
        return res.status(401).json({
          success: false,
          message: "Authentication required",
        });
      }

      const validation = updateProfileSchema.safeParse(req.body);

      if (!validation.success) {
        return res.status(400).json({
          success: false,
          message: "Invalid profile data",
          errors: validation.error.flatten(),
        });
      }

      const [updated] = await db
        .update(usersTable)
        .set({
          ...validation.data,
          updatedAt: new Date(),
        })
        .where(eq(usersTable.id, req.user.id))
        .returning({
          id: usersTable.id,
          name: usersTable.name,
          email: usersTable.email,
          phone: usersTable.phone,
          profileImageUrl: usersTable.profileImageUrl,
          updatedAt: usersTable.updatedAt,
        });

      if (!updated) {
        return res.status(404).json({
          success: false,
          message: "User not found",
        });
      }

      return res.status(200).json({
        success: true,
        message: "Profile updated successfully",
        data: updated,
      });
    } catch (error) {
      console.error("Update profile error:", error);

      return res.status(500).json({
        success: false,
        message: "Internal server error",
      });
    }
  };

  // UPLOAD OR REPLACE MY PROFILE PHOTO
  updateProfilePhoto = async (req: Request, res: Response) => {
    try {
      if (!req.user) {
        return res.status(401).json({
          success: false,
          message: "Authentication required",
        });
      }

      if (!req.file) {
        return res.status(400).json({
          success: false,
          message: "Profile photo is required",
        });
      }

      const [user] = await db
        .select({
          id: usersTable.id,
          profileImageUrl: usersTable.profileImageUrl,
        })
        .from(usersTable)
        .where(eq(usersTable.id, req.user.id))
        .limit(1);

      if (!user) {
        return res.status(404).json({
          success: false,
          message: "User not found",
        });
      }

      const uploaded = await uploadToCloudinary(req.file.buffer);

      try {
        const [updated] = await db
          .update(usersTable)
          .set({
            profileImageUrl: uploaded.secure_url,
            updatedAt: new Date(),
          })
          .where(eq(usersTable.id, req.user.id))
          .returning({
            id: usersTable.id,
            name: usersTable.name,
            email: usersTable.email,
            phone: usersTable.phone,
            profileImageUrl: usersTable.profileImageUrl,
            updatedAt: usersTable.updatedAt,
          });

        if (!updated) {
          await deleteFromCloudinary(uploaded.public_id).catch(console.error);

          return res.status(404).json({
            success: false,
            message: "User not found",
          });
        }

        return res.status(200).json({
          success: true,
          message: "Profile photo updated successfully",
          data: updated,
        });
      } catch (dbError) {
        await deleteFromCloudinary(uploaded.public_id).catch(console.error);

        throw dbError;
      }
    } catch (error) {
      console.error("Update profile photo error:", error);

      return res.status(500).json({
        success: false,
        message: "Failed to update profile photo",
      });
    }
  };
}

export default new ProfileController();
