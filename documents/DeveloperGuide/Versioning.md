# MaterialX Versioning

Beginning with version 2.0.0, the MaterialX project follows [Semantic Versioning](https://semver.org/), where each release is identified by a *major*, *minor*, and *patch* version.  The public API of the project, in the sense of Semantic Versioning, consists of the syntax of MaterialX documents and the [stable API](#api-changes), which is used to read, write, and edit them.  The [evolving API](#api-changes), which includes shader generation and rendering, is not part of this public API, and is allowed to change in minor releases.  The nodes of the data libraries are also allowed to change in minor releases, as version upgrade logic maintains the validity and visual interpretation of documents from earlier versions.

The following table summarizes the changes that are allowed in each category of release, with each component described in the sections below:

| Component | Patch | Minor | Major |
| --- | --- | --- | --- |
| Document syntax | No changes | Additive changes only | Breaking changes allowed, with upgrade logic |
| Stable API | No changes, with binary compatibility | Additive changes only | Breaking changes allowed |
| Evolving API | No changes, with binary compatibility | Breaking changes allowed | Breaking changes allowed |
| Data libraries | Fixes to node behavior only | Changes allowed, with upgrade logic | Changes allowed, with upgrade logic |
| Specification | Clarifications only | Node changes and syntax additions | Syntax revisions |

A patch release contains only bug fixes and optimizations, which leave the syntax rules, the interface of the MaterialX API, and the definitions of nodes unchanged.  All breaking changes are highlighted in the release notes for the new version, along with any fix that is expected to change the rendered appearance of existing documents.

These rules define the minimum version increment that a change requires, and the MaterialX TSC may choose a larger increment for a release of particular significance, such as a major release for a substantial new feature that is purely additive.

## Document Versions

Each revision of the [MaterialX Specification](https://materialx.org/Specification.html) is identified by a major and minor version, matching the major and minor versions of the MaterialX codebase that implements it.  MaterialX documents are marked with the version of the specification they were authored in, for example `<materialx version="2.0">`, and they are valid to load into any MaterialX codebase with an equal or higher version.  All patch releases of a minor version share a single specification and document version, so a patch release is allowed to clarify the text of the specification, but not to change the syntax or nodes that it describes.

### Documents from Earlier Versions

Upgrading of MaterialX documents from earlier versions is handled at import time by the `Document::upgradeVersion()` method, which applies the syntax and node upgrades that have occurred in each previous major and minor version, including those from releases before version 2.0.0.  This allows the syntax conventions of MaterialX and the names and interfaces of nodes to evolve over time, without invalidating documents from earlier versions or changing their visual interpretation.

### Documents from Later Versions

A MaterialX codebase is not expected to support documents from later versions, but the version of a document allows an application to distinguish future content from invalid content:

- A document with the *same* major and minor version as the codebase contains no future content, so any element that is not recognized is reported as a data error.
- A document with a later *minor* version is loaded without modification, and its elements that are not recognized are reported as potential future content rather than as data errors.
- A document with a later *major* version is reported as unsupported, as the meaning of its syntax is allowed to differ from that of the codebase.

A document with a later minor version retains the meaning of all syntax that the codebase understands, but a minor release is allowed to change the definitions of existing nodes as well as adding new ones.  The later version of the document is therefore not a validation error, but it is always reported, whether or not any unrecognized elements are found, so that an application can advise its user that a later version of MaterialX may be required.

## Document Syntax Changes

The following rules describe the changes to the syntax rules of MaterialX documents that are allowed in each release:

- In *patch* releases, no changes are allowed to the syntax rules.
- In *minor* releases, only additive changes are allowed to the syntax rules.
- In *major* releases, breaking changes are allowed to the syntax rules, with the requirement that version upgrade logic be provided for documents from earlier versions.

A change to the syntax rules is *additive* when the syntax of each document from an earlier minor version remains valid in the new version, with the same meaning and without the use of version upgrade logic.  New elements and attributes are additive, as a codebase preserves the elements and attributes of a document that it does not recognize.  Removing or renaming an element or attribute, or changing its meaning, is a breaking change.  A codebase is therefore able to parse any document with its own major version, including one from a later minor version.

## API Changes

The [MaterialX API](https://materialx.org/docs/api/classes.html) is divided into two tiers by module:

- The *stable API* consists of the MaterialXCore and MaterialXFormat modules, which are used to read, write, and edit MaterialX documents, along with their Python and JavaScript bindings.
- The *evolving API* consists of all other modules, including the shader generation and rendering modules for each target, along with their Python and JavaScript bindings.

The following rules describe the categories of API changes that are allowed in each release:

- In *patch* releases, no changes are allowed to the interface of either tier of the MaterialX API, and binary compatibility of the C++ libraries is maintained.  Fixes and optimizations are allowed to the code behind this interface.  A shared library from a patch release can replace that of any earlier patch release of the same minor version, without recompiling client code.
- In *minor* releases, only additive changes are allowed to the stable API, while breaking changes are allowed to the evolving API, so that the architecture of shader generation and rendering can continue to evolve.  Binary compatibility is not maintained across minor releases, so client code requires recompilation.
- In *major* releases, breaking changes are allowed to both tiers of the MaterialX API, though their benefit should be carefully weighed against their cost.

A change to the stable API is *additive* when client code written against an earlier minor version compiles without modification, and observes the same behavior from each call that it makes.  New classes, functions, methods, and overloads are additive, as are new parameters with default values that reproduce the earlier behavior of a call.  The removal or renaming of an API call is not additive, and neither is a change to its signature or its documented behavior, other than the fix of a bug.  A call in the stable API that is planned for removal is first marked as deprecated in a minor release, and is removed no earlier than the next major release.  This requirement does not apply to the evolving API, where a call can be removed in any minor release.

The requirement for binary compatibility limits the fixes that are eligible for a patch release.  A fix that changes the signature of a function, or the data members or virtual methods of a class, is not binary compatible, and is deferred to the next minor release, even where it is confined to the evolving API.

A module can be moved from the evolving API to the stable API in any minor release, by decision of the MaterialX TSC, as this only adds to the guarantees that are made to client code.  Moving a module from the stable API to the evolving API removes these guarantees, so it is a breaking change, and is allowed only in a major release.  Both changes are highlighted in the release notes for the new version.

## Data Library Changes

The rules for the [MaterialX Data Libraries](https://github.com/AcademySoftwareFoundation/MaterialX/tree/main/libraries) distinguish between two aspects of a node:

- The *interface* of a node is the full content of its definition, including its name and version, the names, types, and default values of its inputs and outputs, and its documentation and user interface metadata.
- The *behavior* of a node is the result that it computes from its inputs, as provided by its implementations in the data libraries.

Each MaterialX release maintains the validity and visual interpretation of documents from earlier versions, apart from the fixes described below.  This is achieved through version upgrade logic, which is associated with the major and minor version of each document, and it determines the changes that are allowed in each release:

- In *patch* releases, no new nodes are allowed, and no changes are allowed to the interface of an existing node.  All patch releases of a minor version share a single document version, so they share a single set of node definitions, and version upgrade logic is not applied between them.
- In *minor* and *major* releases, new nodes are allowed, along with changes to the names, versions, and interfaces of existing nodes, with the requirement that version upgrade logic be provided for documents from earlier versions.  A new input on an existing node requires a default value that reproduces the earlier behavior of the node.

### Fixes to Nodes

A fix to the behavior of a node is allowed in any release, including a patch release, when it improves the alignment of the node with its specification.  Such a fix can change the rendered appearance of existing documents, and this is not considered a breaking change, as the documents were not previously being rendered as specified.  A fix that is expected to produce a visible change in rendered appearance should be discussed with the MaterialX community before it is merged.

An optimization to the implementation of a node is also allowed in any release, when it leaves the behavior of the node unchanged.

A fix to the interface of a node, such as the correction of a default value or a documentation string, is a change to its definition, and is allowed only in minor and major releases.

A new implementation of an existing node, such as an implementation for a target that was not previously supported, is an addition rather than a fix, and is also allowed only in minor and major releases.

Version upgrade logic is required only where a change affects content that was previously valid and rendered as specified.  It is not required for a fix to the interface of a node, or for the removal of content that never functioned, such as a node that was never implemented or a connection that no implementation supported.

### Custom Node Implementations

An application that maintains its own implementations of MaterialX nodes, in place of those provided by the data libraries, should expect the definitions of these nodes to remain unchanged across the patch releases of a minor version, and to change in minor releases.  A custom implementation that is written in C++ against the shader generation modules makes use of the evolving API, and can also require updates in a minor release.

### MaterialX Content in Other Formats

The rules above maintain the validity of MaterialX documents, where version upgrade logic is applied at import time.  Where an application stores references to MaterialX nodes in another format, such as a shading network in a scene description, version upgrade logic is not applied automatically, and a minor release is allowed to change the names and interfaces of the nodes that are referenced.

Such an application should record the major and minor version of MaterialX alongside the content that it stores.  It can then maintain the validity of this content by constructing a MaterialX document of the recorded version and upgrading it with `Document::upgradeVersion()`, or by applying the node changes that are listed in the release notes for each later version.

## Release Branches

Major and minor releases are built from the `main` branch of the MaterialX repository, and the patch releases of each minor version are built from a release branch, for example `release/2.0`.  This workflow is described in the [Repository Structure and Commit Policy](https://github.com/AcademySoftwareFoundation/MaterialX/blob/main/CONTRIBUTING.md#repository-structure-and-commit-policy) section of the contributing guide.  The period over which a minor version receives patch releases is determined by the MaterialX TSC.

## Earlier Releases

Releases before version 2.0.0 used an earlier versioning system, in which the third version number represented engineering advances within a specification version, and allowed additive changes to both the data libraries and the MaterialX API.  The rules on this page apply only to releases with a major version of 2 or greater.

Since new nodes and node inputs are introduced in minor releases rather than patch releases, minor releases are expected to be more frequent than in the earlier system.  Each minor release brings a new document version, a new revision of the specification, and a new release branch, and it requires client code to be recompiled.
