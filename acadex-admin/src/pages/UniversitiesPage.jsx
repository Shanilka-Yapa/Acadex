import { useEffect, useState } from "react";
import {
  Plus,
  Search,
  GraduationCap,
  MoreVertical,
  Pencil,
  Power,
  X,
  Building2,
  Globe,
} from "lucide-react";

import {
  collection,
  addDoc,
  getDocs,
  updateDoc,
  doc,
  serverTimestamp,
} from "firebase/firestore";

import { db } from "../firebase";

export default function UniversitiesPage() {
  const [universities, setUniversities] = useState([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");

  const [search, setSearch] = useState("");
  const [modalOpen, setModalOpen] = useState(false);
  const [editingUniversity, setEditingUniversity] = useState(null);
  const [menuOpen, setMenuOpen] = useState(null);

  const [formData, setFormData] = useState({
    name: "",
    shortName: "",
    country: "",
  });

  // Load universities from Firestore
  useEffect(() => {
    const fetchUniversities = async () => {
      try {
        setLoading(true);
        setError("");

        const snapshot = await getDocs(collection(db, "universities"));

        const universityList = snapshot.docs.map((document) => ({
          id: document.id,
          ...document.data(),
        }));

        setUniversities(universityList);
      } catch (error) {
        console.error("Error loading universities:", error);
        setError("Failed to load universities. Please try again.");
      } finally {
        setLoading(false);
      }
    };

    fetchUniversities();
  }, []);

  // Search universities
  const filteredUniversities = universities.filter((university) =>
    `${university.name} ${university.shortName} ${university.country}`
      .toLowerCase()
      .includes(search.toLowerCase()),
  );

  // Open Add modal
  const openAddModal = () => {
    setEditingUniversity(null);
    setFormData({
      name: "",
      shortName: "",
      country: "",
    });
    setError("");
    setModalOpen(true);
  };

  // Open Edit modal
  const openEditModal = (university) => {
    setEditingUniversity(university);

    setFormData({
      name: university.name,
      shortName: university.shortName,
      country: university.country,
    });

    setError("");
    setModalOpen(true);
    setMenuOpen(null);
  };

  // Close modal
  const closeModal = () => {
    setModalOpen(false);
    setEditingUniversity(null);
  };

  // Add or update university
  const handleSubmit = async (e) => {
    e.preventDefault();
    setError("");
    setSaving(true);

    try {
      const universityData = {
        name: formData.name.trim(),
        shortName: formData.shortName.trim(),
        country: formData.country.trim(),
      };

      if (editingUniversity) {
        const universityRef = doc(db, "universities", editingUniversity.id);

        await updateDoc(universityRef, universityData);

        setUniversities((previous) =>
          previous.map((university) =>
            university.id === editingUniversity.id
              ? { ...university, ...universityData }
              : university,
          ),
        );
      } else {
        const docRef = await addDoc(collection(db, "universities"), {
          ...universityData,
          active: true,
          createdAt: serverTimestamp(),
        });

        setUniversities((previous) => [
          ...previous,
          {
            id: docRef.id,
            ...universityData,
            active: true,
          },
        ]);
      }

      closeModal();
    } catch (error) {
      console.error("Error saving university:", error);
      setError("Failed to save university. Please try again.");
    } finally {
      setSaving(false);
    }
  };

  // Activate or deactivate university
  const toggleStatus = async (id) => {
    setError("");

    try {
      const university = universities.find((item) => item.id === id);

      if (!university) return;

      const newStatus = !university.active;

      await updateDoc(doc(db, "universities", id), {
        active: newStatus,
      });

      setUniversities((previous) =>
        previous.map((item) =>
          item.id === id ? { ...item, active: newStatus } : item,
        ),
      );

      setMenuOpen(null);
    } catch (error) {
      console.error("Error updating university status:", error);
      setError("Failed to update university status. Please try again.");
    }
  };

  return (
    <div className="page-content space-y-6">
      {/* Page heading */}
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
        <div>
          <h1 className="text-2xl font-bold text-[#001744]">Universities</h1>
          <p className="mt-1 text-sm text-slate-500">
            Manage universities registered on the Acadex platform.
          </p>
        </div>

        <button
          onClick={openAddModal}
          className="flex items-center justify-center gap-2 rounded-lg bg-[#001744] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[#0B2B60]"
        >
          <Plus size={18} />
          Add University
        </button>
      </div>

      {/* Statistics */}
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-3">
        <div className="rounded-xl border border-slate-200 bg-white p-5">
          <div className="flex items-center justify-between">
            <p className="text-sm text-slate-500">Total Universities</p>
            <GraduationCap className="text-[#5B7FA3]" size={22} />
          </div>
          <p className="mt-3 text-2xl font-bold text-[#001744]">
            {universities.length}
          </p>
        </div>

        <div className="rounded-xl border border-slate-200 bg-white p-5">
          <div className="flex items-center justify-between">
            <p className="text-sm text-slate-500">Active Universities</p>
            <Building2 className="text-green-600" size={22} />
          </div>
          <p className="mt-3 text-2xl font-bold text-[#001744]">
            {universities.filter((university) => university.active).length}
          </p>
        </div>

        <div className="rounded-xl border border-slate-200 bg-white p-5">
          <div className="flex items-center justify-between">
            <p className="text-sm text-slate-500">Inactive Universities</p>
            <Globe className="text-slate-400" size={22} />
          </div>
          <p className="mt-3 text-2xl font-bold text-[#001744]">
            {universities.filter((university) => !university.active).length}
          </p>
        </div>
      </div>

      {/* Error message */}
      {error && (
        <div className="rounded-lg border border-red-200 bg-red-50 px-4 py-3 text-sm text-red-600">
          {error}
        </div>
      )}

      {/* University table */}
      <div className="overflow-hidden rounded-xl border border-slate-200 bg-white">
        <div className="flex flex-col justify-between gap-4 border-b border-slate-100 p-5 sm:flex-row sm:items-center">
          <div>
            <h2 className="font-semibold text-[#001744]">
              Registered Universities
            </h2>
            <p className="mt-1 text-xs text-slate-500">
              View and manage university details.
            </p>
          </div>

          <div className="flex items-center gap-2 rounded-lg border border-slate-200 px-3">
            <Search size={17} className="text-slate-400" />
            <input
              type="text"
              placeholder="Search universities..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              className="h-10 w-full text-sm outline-none sm:w-56"
            />
          </div>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full min-w-[650px] text-left">
            <thead className="bg-slate-50 text-xs uppercase tracking-wide text-slate-500">
              <tr>
                <th className="px-6 py-4 font-semibold">University</th>
                <th className="px-6 py-4 font-semibold">Short Name</th>
                <th className="px-6 py-4 font-semibold">Country</th>
                <th className="px-6 py-4 font-semibold">Status</th>
                <th className="px-6 py-4 text-right font-semibold">Actions</th>
              </tr>
            </thead>

            <tbody className="divide-y divide-slate-100">
              {loading ? (
                <tr>
                  <td colSpan="5" className="px-6 py-12 text-center">
                    <p className="text-sm text-slate-500">
                      Loading universities...
                    </p>
                  </td>
                </tr>
              ) : filteredUniversities.length > 0 ? (
                filteredUniversities.map((university) => (
                  <tr
                    key={university.id}
                    className="transition hover:bg-slate-50"
                  >
                    <td className="px-6 py-4">
                      <div className="flex items-center gap-3">
                        <div className="flex h-10 w-10 items-center justify-center rounded-lg bg-[#EAF2FC] text-[#001744]">
                          <GraduationCap size={21} />
                        </div>
                        <span className="text-sm font-semibold text-slate-800">
                          {university.name}
                        </span>
                      </div>
                    </td>

                    <td className="px-6 py-4 text-sm text-slate-600">
                      {university.shortName}
                    </td>

                    <td className="px-6 py-4 text-sm text-slate-600">
                      {university.country}
                    </td>

                    <td className="px-6 py-4">
                      <span
                        className={`rounded-full px-3 py-1 text-xs font-medium ${
                          university.active
                            ? "bg-green-50 text-green-700"
                            : "bg-slate-100 text-slate-500"
                        }`}
                      >
                        {university.active ? "Active" : "Inactive"}
                      </span>
                    </td>

                    <td className="relative px-6 py-4 text-right">
                      <button
                        onClick={() =>
                          setMenuOpen(
                            menuOpen === university.id ? null : university.id,
                          )
                        }
                        className="rounded-lg p-2 text-slate-500 hover:bg-slate-100"
                        aria-label="University actions"
                      >
                        <MoreVertical size={19} />
                      </button>

                      {menuOpen === university.id && (
                        <div className="absolute right-8 top-12 z-10 w-44 rounded-lg border border-slate-200 bg-white py-1 text-left shadow-lg">
                          <button
                            onClick={() => openEditModal(university)}
                            className="flex w-full items-center gap-2 px-4 py-2.5 text-sm text-slate-700 hover:bg-slate-50"
                          >
                            <Pencil size={15} />
                            Edit details
                          </button>

                          <button
                            onClick={() => toggleStatus(university.id)}
                            className="flex w-full items-center gap-2 px-4 py-2.5 text-sm text-slate-700 hover:bg-slate-50"
                          >
                            <Power size={15} />
                            {university.active ? "Deactivate" : "Activate"}
                          </button>
                        </div>
                      )}
                    </td>
                  </tr>
                ))
              ) : (
                <tr>
                  <td colSpan="5" className="px-6 py-12 text-center">
                    <p className="text-sm font-medium text-slate-600">
                      No universities found.
                    </p>
                    <p className="mt-1 text-xs text-slate-400">
                      Try a different search term.
                    </p>
                  </td>
                </tr>
              )}
            </tbody>
          </table>
        </div>

        <div className="border-t border-slate-100 px-6 py-4">
          <p className="text-xs text-slate-500">
            Showing {filteredUniversities.length} of {universities.length}{" "}
            universities
          </p>
        </div>
      </div>

      {/* Add / Edit modal */}
      {modalOpen && (
        <div
          className="fixed inset-0 z-50 flex items-center justify-center bg-[#001744]/50 px-4 py-6 backdrop-blur-sm"
          onClick={closeModal}
        >
          <div
            className="w-full max-w-lg rounded-2xl bg-white p-6 shadow-2xl sm:p-8"
            onClick={(e) => e.stopPropagation()}
          >
            <div className="mb-6 flex items-start justify-between">
              <div>
                <h2 className="text-xl font-bold text-[#001744]">
                  {editingUniversity ? "Edit University" : "Add University"}
                </h2>
                <p className="mt-1 text-sm text-slate-500">
                  {editingUniversity
                    ? "Update the university information."
                    : "Enter the details of the new university."}
                </p>
              </div>

              <button
                onClick={closeModal}
                className="rounded-lg p-2 text-slate-400 transition hover:bg-slate-100 hover:text-slate-700"
                aria-label="Close modal"
              >
                <X size={20} />
              </button>
            </div>

            <form onSubmit={handleSubmit} className="space-y-5">
              <div>
                <label className="mb-2 block text-sm font-medium text-slate-700">
                  University Name
                </label>
                <input
                  type="text"
                  required
                  value={formData.name}
                  onChange={(e) =>
                    setFormData({ ...formData, name: e.target.value })
                  }
                  placeholder="e.g. University of Ruhuna"
                  className="h-11 w-full rounded-lg border border-slate-300 px-3 text-sm outline-none transition focus:border-[#5B7FA3] focus:ring-2 focus:ring-[#C2DEFE]"
                />
              </div>

              <div>
                <label className="mb-2 block text-sm font-medium text-slate-700">
                  Short Name
                </label>
                <input
                  type="text"
                  required
                  value={formData.shortName}
                  onChange={(e) =>
                    setFormData({ ...formData, shortName: e.target.value })
                  }
                  placeholder="e.g. UoR"
                  className="h-11 w-full rounded-lg border border-slate-300 px-3 text-sm outline-none transition focus:border-[#5B7FA3] focus:ring-2 focus:ring-[#C2DEFE]"
                />
              </div>

              <div>
                <label className="mb-2 block text-sm font-medium text-slate-700">
                  Country
                </label>
                <input
                  type="text"
                  required
                  value={formData.country}
                  onChange={(e) =>
                    setFormData({ ...formData, country: e.target.value })
                  }
                  placeholder="e.g. Sri Lanka"
                  className="h-11 w-full rounded-lg border border-slate-300 px-3 text-sm outline-none transition focus:border-[#5B7FA3] focus:ring-2 focus:ring-[#C2DEFE]"
                />
              </div>

              <div className="flex flex-col-reverse gap-3 border-t border-slate-100 pt-5 sm:flex-row sm:justify-end">
                <button
                  type="button"
                  onClick={closeModal}
                  disabled={saving}
                  className="rounded-lg border border-slate-300 px-5 py-2.5 text-sm font-semibold text-slate-600 transition hover:bg-slate-50 disabled:opacity-60"
                >
                  Cancel
                </button>

                <button
                  type="submit"
                  disabled={saving}
                  className="rounded-lg bg-[#001744] px-5 py-2.5 text-sm font-semibold text-white transition hover:bg-[#0B2B60] disabled:cursor-not-allowed disabled:opacity-60"
                >
                  {saving
                    ? "Saving..."
                    : editingUniversity
                      ? "Save Changes"
                      : "Add University"}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
