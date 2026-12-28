package app.productivity

import android.content.Context
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.security.GeneralSecurityException
import java.security.KeyStore
import java.security.SecureRandom
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

/**
 * Keeps the app's master key in a file that is encrypted with a key from Android's Keystore.
 *
 * The Keystore key cannot leave the phone, so a copy of the app's files is useless elsewhere.
 * It does not need the user to be present, because reminders are rescheduled in the background.
 */
class KeyVault(context: Context) {
    private val file = File(context.filesDir, "master.key")

    /** Null if there is no key yet. Throws if there is one that cannot be opened. */
    fun read(): ByteArray? {
        if (!file.exists()) return null
        val wrapping = keyStore().getKey(ALIAS, null) as? SecretKey
            ?: throw GeneralSecurityException("The Keystore key is gone")
        val stored = file.readBytes()
        val cipher = Cipher.getInstance(CIPHER)
        cipher.init(Cipher.DECRYPT_MODE, wrapping, GCMParameterSpec(TAG_BITS, stored, 0, IV_LENGTH))
        return cipher.doFinal(stored, IV_LENGTH, stored.size - IV_LENGTH)
    }

    fun create(): ByteArray {
        check(!file.exists()) { "There is a key already" }
        val master = ByteArray(KEY_LENGTH).also { SecureRandom().nextBytes(it) }
        val cipher = Cipher.getInstance(CIPHER)
        cipher.init(Cipher.ENCRYPT_MODE, newWrappingKey())
        val partial = File(file.path + ".part")
        FileOutputStream(partial).use {
            it.write(cipher.iv + cipher.doFinal(master))
            it.fd.sync()
        }
        check(partial.renameTo(file)) { "The key could not be stored" }
        // Nothing may be encrypted with a key that cannot be read back.
        check(read().contentEquals(master)) { "The key could not be verified" }
        return master
    }

    fun forget() {
        file.delete()
        keyStore().deleteEntry(ALIAS)
    }

    private fun keyStore() = KeyStore.getInstance(PROVIDER).apply { load(null) }

    private fun newWrappingKey(): SecretKey =
        KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, PROVIDER).run {
            init(
                KeyGenParameterSpec.Builder(ALIAS, KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
                    .setKeySize(256)
                    .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
                    .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
                    .build(),
            )
            generateKey()
        }

    companion object {
        private const val PROVIDER = "AndroidKeyStore"
        private const val ALIAS = "master"
        private const val CIPHER = "AES/GCM/NoPadding"
        private const val KEY_LENGTH = 32
        private const val IV_LENGTH = 12
        private const val TAG_BITS = 128

        /** Every Flutter engine that opens the database needs this. */
        fun register(context: Context, messenger: BinaryMessenger) {
            val vault = KeyVault(context.applicationContext)
            MethodChannel(messenger, "app.productivity/keys").setMethodCallHandler { call, reply ->
                try {
                    when (call.method) {
                        "read" -> reply.success(vault.read())
                        "create" -> reply.success(vault.create())
                        "forget" -> reply.success(vault.forget().let { null })
                        else -> reply.notImplemented()
                    }
                } catch (error: Exception) {
                    // The class name only: messages must not reach logs or the screen.
                    reply.error("key", error.javaClass.simpleName, null)
                }
            }
        }
    }
}
