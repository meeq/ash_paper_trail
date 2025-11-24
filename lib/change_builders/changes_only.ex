# SPDX-FileCopyrightText: 2022 ash_paper_trail contributors <https://github.com/ash-project/ash_paper_trail/graphs.contributors>
#
# SPDX-License-Identifier: MIT

defmodule AshPaperTrail.ChangeBuilders.ChangesOnly do
  @moduledoc false
  def build_changes(attributes, changeset, result) do
    Enum.reduce(attributes, %{}, &build_attribute_change(&1, changeset, result, &2))
  end

  def build_attribute_change(attribute, changeset, result, changes) do
    if Ash.Changeset.changing_attribute?(changeset, attribute.name) do
      value = Map.get(result, attribute.name)

      case dump_to_embedded(attribute, value) do
        {:ok, dumped_value} ->
          Map.put(changes, attribute.name, dumped_value)

        :error ->
          changes
      end
    else
      changes
    end
  end

  defp dump_to_embedded(_attribute, %Ash.NotLoaded{}), do: :error

  defp dump_to_embedded(attribute, value) do
    Ash.Type.dump_to_embedded(attribute.type, value, attribute.constraints)
  end
end
