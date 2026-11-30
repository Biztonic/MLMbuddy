package com.example.m3expressive.data

import android.content.Context
import android.content.SharedPreferences

data class DirectSellingCompany(
    val id: String,
    val name: String,
    val segment: String,
    val motto: String,
    val popularProducts: String
)

object CompanyDirectory {
    val companies = listOf(
        DirectSellingCompany(
            id = "vestige",
            name = "Vestige Marketing",
            segment = "Health, Personal Care & Agri",
            motto = "Wish You Wellth",
            popularProducts = "Spirulina, Assure, Agri 82, Veslim"
        ),
        DirectSellingCompany(
            id = "modicare",
            name = "Modicare Limited",
            segment = "FMCG, Wellness & Lifestyle",
            motto = "Soch Badlo, Khudko Badlo, Desh Badlo",
            popularProducts = "Well Noni, Urban Color, Schloka, SteriClean"
        ),
        DirectSellingCompany(
            id = "amway",
            name = "Amway Global",
            segment = "Nutrition, Beauty & Home",
            motto = "Helping People Live Better Lives",
            popularProducts = "Nutrilite All Plant Protein, Artistry, Glister, SA8"
        ),
        DirectSellingCompany(
            id = "herbalife",
            name = "Herbalife Nutrition",
            segment = "Weight Management & Nutrition",
            motto = "Making the World Healthier & Happier",
            popularProducts = "Formula 1 Shake, Afresh Energy Drink, Personalized Protein"
        ),
        DirectSellingCompany(
            id = "flp",
            name = "Forever Living Products (FLP)",
            segment = "Aloe Vera & Bee Wellness",
            motto = "The Aloe Vera Company",
            popularProducts = "Aloe Vera Gel, Forever Bright Toothgel, Bee Pollen"
        ),
        DirectSellingCompany(
            id = "mi_lifestyle",
            name = "Mi Lifestyle Marketing",
            segment = "Ayurveda & Healthcare",
            motto = "Towards a Better Life",
            popularProducts = "Elements Wellness, ON&ON, Mi Home"
        ),
        DirectSellingCompany(
            id = "atomy",
            name = "Atomy Global",
            segment = "Korean Skincare & Daily Care",
            motto = "Absolute Quality, Absolute Price",
            popularProducts = "HemoHIM, The Fame Skincare, Evening Care"
        ),
        DirectSellingCompany(
            id = "oriflame",
            name = "Oriflame",
            segment = "Beauty, Skincare & Fragrance",
            motto = "Your Dreams – Our Inspiration",
            popularProducts = "NovAge, Tender Care, Giordani Gold, WellnessPack"
        ),
        DirectSellingCompany(
            id = "rcm",
            name = "RCM Business",
            segment = "FMCG, Grocery & Apparel",
            motto = "Transforming Lives Through Direct Selling",
            popularProducts = "Health Guard Rice Bran Oil, Nutricharge, GoodDot"
        ),
        DirectSellingCompany(
            id = "dxn",
            name = "DXN Global",
            segment = "Ganoderma & Mushroom Wellness",
            motto = "One Dragon, One World, One Market",
            popularProducts = "RG & GL Capsules, Lingzhi Black Coffee, Ganozhi"
        ),
        DirectSellingCompany(
            id = "asclepius",
            name = "Asclepius Wellness (AWPL)",
            segment = "Ayurvedic Healthcare",
            motto = "Health & Wealth Mission",
            popularProducts = "DenteDoc, OrthoDoc, ThyroDoc, Aloe Vera"
        ),
        DirectSellingCompany(
            id = "other",
            name = "Independent Direct Selling",
            segment = "Network Marketing & Direct Sales",
            motto = "Independent Distributor & Leader",
            popularProducts = "Custom Direct Selling Products & Services"
        )
    )

    fun findById(id: String?): DirectSellingCompany? {
        if (id == null) return null
        return companies.find { it.id.equals(id, ignoreCase = true) || it.name.equals(id, ignoreCase = true) }
    }
}

class CompanyPreferenceManager(context: Context) {
    private val prefs: SharedPreferences = context.getSharedPreferences("mlm_buddy_prefs", Context.MODE_PRIVATE)

    companion object {
        private const val KEY_SELECTED_COMPANY_ID = "selected_company_id"
    }

    fun getSelectedCompany(): DirectSellingCompany? {
        val id = prefs.getString(KEY_SELECTED_COMPANY_ID, null) ?: return null
        return CompanyDirectory.findById(id)
    }

    fun setSelectedCompany(company: DirectSellingCompany) {
        prefs.edit().putString(KEY_SELECTED_COMPANY_ID, company.id).apply()
    }

    fun clearSelectedCompany() {
        prefs.edit().remove(KEY_SELECTED_COMPANY_ID).apply()
    }
}
