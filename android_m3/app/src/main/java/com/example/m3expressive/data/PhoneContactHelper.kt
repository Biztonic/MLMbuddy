package com.example.m3expressive.data

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.provider.ContactsContract
import androidx.core.content.ContextCompat

data class PhoneContact(
    val id: String,
    val name: String,
    val phone: String,
    val email: String = ""
)

object PhoneContactHelper {

    fun hasContactPermission(context: Context): Boolean {
        return ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.READ_CONTACTS
        ) == PackageManager.PERMISSION_GRANTED
    }

    fun getDeviceContacts(context: Context): List<PhoneContact> {
        if (!hasContactPermission(context)) {
            return emptyList()
        }

        val contactsList = mutableListOf<PhoneContact>()
        val seenPhones = mutableSetOf<String>()
        val contentResolver = context.contentResolver

        val projection = arrayOf(
            ContactsContract.CommonDataKinds.Phone.CONTACT_ID,
            ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
            ContactsContract.CommonDataKinds.Phone.NUMBER
        )

        try {
            val cursor = contentResolver.query(
                ContactsContract.CommonDataKinds.Phone.CONTENT_URI,
                projection,
                null,
                null,
                "${ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME} ASC"
            )

            cursor?.use {
                val idIndex = it.getColumnIndex(ContactsContract.CommonDataKinds.Phone.CONTACT_ID)
                val nameIndex = it.getColumnIndex(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME)
                val numberIndex = it.getColumnIndex(ContactsContract.CommonDataKinds.Phone.NUMBER)

                while (it.moveToNext()) {
                    val id = if (idIndex != -1) it.getString(idIndex) ?: "" else ""
                    val name = if (nameIndex != -1) it.getString(nameIndex) ?: "" else ""
                    val rawNumber = if (numberIndex != -1) it.getString(numberIndex) ?: "" else ""
                    val cleanNumber = rawNumber.trim()

                    if (name.isNotBlank() && cleanNumber.isNotBlank()) {
                        // Avoid duplicate phone entries
                        val normalizedKey = "$name:$cleanNumber"
                        if (!seenPhones.contains(normalizedKey)) {
                            seenPhones.add(normalizedKey)
                            contactsList.add(
                                PhoneContact(
                                    id = id,
                                    name = name,
                                    phone = cleanNumber,
                                    email = ""
                                )
                            )
                        }
                    }
                }
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }

        return contactsList.sortedBy { it.name.lowercase() }
    }
}
